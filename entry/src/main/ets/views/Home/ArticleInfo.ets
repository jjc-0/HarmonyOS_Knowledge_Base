// 导入路由模块，用于页面跳转和参数传递
import router from '@ohos.router';
// 导入文章内容API服务
import articleContentApi from '../../api/ArticleContentApi';
// 导入文章内容数据类型定义
import { ArticleContentData } from '../../api/ArticleContentApi.type';
// 导入富文本组件
import { LearnRichText } from '../../components/LearnRichText';
// 导入Toast工具函数
import { showToast } from '../../utils/Toast';

// 定义路由参数接口
interface RouterParams {
  articleId: number  // 文章ID参数
}

@Entry  // 标记为入口组件
@Component  // 标记为自定义组件
export struct ArticleInfo {

  // 文章数据状态变量，使用默认值初始化
  @State articleData: ArticleContentData = {
    id: 0,
    avatarUri: '',        // 作者头像
    nickname: '',         // 作者昵称
    title: '',            // 文章标题
    content: '',          // 文章内容(HTML格式)
    readCount: 0,         // 阅读数
    likeCount: 0,         // 点赞数
    collectCount: 0,      // 收藏数
    coverUrl: '',         // 封面图URL
    contentCategory: '',  // 内容分类
    platformCategory: '', // 平台分类
    difficultyCategory: '', // 难度分类
    isLike: false,        // 当前用户是否点赞
    isCollect: false,     // 当前用户是否收藏
    time: ''              // 发布时间
  }

  // 组件即将显示时的生命周期函数
  async aboutToAppear() {
    // 从路由获取参数
    const params = router.getParams() as RouterParams;
    const articleId = params.articleId;

    // 如果有文章ID，则获取文章详情
    if (articleId) {
      const res = await articleContentApi.getArticleContentInfo(articleId);
      // 更新状态变量，触发UI刷新
      this.articleData = res;
    }
  }

  // 作者信息构建函数
  @Builder
  AuthorInfo() {
    Row() {
      // 作者头像
      Image(this.articleData.avatarUri)
        .width(40)
        .height(40)
        .margin({ right: 10 })
        .borderRadius(20)  // 圆形头像

      // 作者昵称
      Text(this.articleData.nickname)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .padding({ bottom: 8 })
  }

  // 点赞切换处理函数
  async toggleLike() {
    // 确保有有效的文章ID
    if (!this.articleData.id) return;

    try {
      // 调用点赞API
      await articleContentApi.likeArticleContent(this.articleData.id);

      // 更新本地状态
      this.articleData.isLike = !this.articleData.isLike;
      // 根据点赞状态增减计数
      this.articleData.likeCount += this.articleData.isLike ? 1 : -1;
    } catch (error) {
      // 错误处理
      showToast('点赞失败，请重试');
    }
  }

  // 收藏切换处理函数
  async toggleCollect() {
    if (!this.articleData.id) return;

    try {
      // 调用收藏API
      await articleContentApi.collectArticleContent(this.articleData.id);

      // 更新本地状态
      this.articleData.isCollect = !this.articleData.isCollect;
      this.articleData.collectCount += this.articleData.isCollect ? 1 : -1;
    } catch (error) {
      showToast('收藏失败，请重试');
    }
  }

  // 统计信息构建函数（阅读量/点赞/收藏/时间等）
  @Builder
  StatsInfo() {
    Row() {
      // 左侧统计信息
      Row() {
        Text(`${this.articleData.readCount} 阅读 |`).fontSize(10)
        Text(`${this.articleData.likeCount} 喜欢 |`).fontSize(10)
        Text(`${this.articleData.collectCount} 收藏 | `).fontSize(10)
        Text(`${this.articleData.time} |`).fontSize(10)
        // 分类标签（示例数据）
        Text('鸿蒙 | 基础知识')
          .fontSize(10)
          .fontColor('#1a73e8')
      }
      .layoutWeight(1)  // 占据剩余空间

      // 右侧操作按钮
      Row() {
        // 点赞图标（根据状态显示不同图标）
        Image(this.articleData.isLike ? $r('app.media.icon_like_selected') : $r('app.media.icon_like_default'))
          .width(18)
          .height(18)
          .margin({ right: 10 })
          .onClick(() => {
            this.toggleLike();  // 绑定点赞事件
          })

        // 收藏图标（根据状态显示不同图标）
        Image(this.articleData.isCollect ? $r('app.media.icon_collect_selected') : $r('app.media.icon_collect_default'))
          .width(18)
          .height(18)
          .onClick(() => {
            this.toggleCollect();  // 绑定收藏事件
          })
      }
    }
    .width('100%')
    .padding({ bottom: 15 })
    .justifyContent(FlexAlign.SpaceBetween)  // 两端对齐
  }

  // 组件构建函数
  build() {
    Column() {
      // 顶部标题栏
      Row({ space: 10 }) {
        // 返回按钮
        Image($r('app.media.icpn_back_black'))
          .width(30)
          .height(30)
          .onClick(() => {
            router.back()  // 返回上一页
          })

        // 页面标题
        Text('内容详情')
          .fontColor($r('app.color.text_color'))
          .fontWeight(FontWeight.Bold)
          .fontSize(22)
          .layoutWeight(1)  // 占据剩余空间
          .textAlign(TextAlign.Start)
      }
      .width('100%')
      .padding({ bottom: 20, top: 10 })

      // 文章头部信息区域
      Column() {
        // 文章标题
        Text(this.articleData.title)
          .fontColor($r('app.color.text_color'))
          .width('100%')
          .fontWeight(FontWeight.Bold)
          .fontSize(18)
          .padding({ bottom: 10 })

        // 作者信息
        this.AuthorInfo()
        // 统计信息和操作按钮
        this.StatsInfo()
      }
      .width('100%')
      .padding({ left: 15, right: 15 })
      // 底部边框分隔线
      .border({
        width: { bottom: 1 },
        color: { bottom: 'app.color.text_color' }
      })

      // 文章内容区域（可滚动）
      Scroll() {
        Column({ space: 20 }) {
          // 使用富文本组件渲染文章内容
          LearnRichText({ richTextContent: this.articleData.content })
        }
        .width('100%')
        .padding(20)
      }
      .scrollable(ScrollDirection.Vertical)  // 垂直滚动
      .scrollBar(BarState.On)  // 显示滚动条
      .layoutWeight(1)  // 占据剩余空间
    }
    .width('100%')
    .height('100%')
    .padding({ left: 15, right: 15 })
    .backgroundColor($r('app.color.background_color'))  // 设置背景色
  }
}