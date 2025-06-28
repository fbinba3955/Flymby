/**
 * 添加Emby服务器页面
 * @description: 添加Emby服务器配置页面
 * @author shijianting
 * @date 2025/05/28
 */

import { router } from '@kit.ArkUI';
import { DialogHelper } from '@pura/harmony-dialog';
import { ToastUtil } from '@pura/harmony-utils';
import { LoginRequest } from '../../../api/emby/LoginRequest';
import ResponseResult from '../../../api/ResponseResult';
import Constants from '../../../constants/Constants';
import UiUtils from '../../../utils/UiUtil';
import { AuthenticateByNameResponse } from '../../../viewmodel/response/AuthenticateByNameResponse';
import { ServerInfoData } from '../../../viewmodel/ServerInfoData';

@Builder
export function AddEmbyServerPageBuilder(name: string, param: Record<string, Object>) {
  AddEmbyServerPage({ param: param })
}

@Component
export struct AddEmbyServerPage {

  @Consume('navPathStack') navPathStack:NavPathStack

  @State serverName: string = '我的Emby';
  @State protocol: string = 'HTTP';
  @State address: string = '';
  @State port: string = '8096';
  @State username: string = '';
  @State password: string = '';
  @State isPasswordVisible: boolean = false;
  @State isLoading: boolean = false;
  @State protocols: string[] = ['HTTP', 'HTTPS'];
  private param: Record<string, Object> = {};

  @StorageLink(Constants.EMBY_SERVERS) embyList: ServerInfoData[] = [] // Emby服务器列表

  aboutToAppear() {
    // 初始化参数
    if (this.param && this.param.serverInfo) {
      // 如果是编辑模式，加载已有服务器信息
      const serverInfo = this.param.serverInfo as Record<string, string>;
      this.serverName = serverInfo.name || '我的Emby';
      this.protocol = serverInfo.protocol || 'HTTP';
      this.address = serverInfo.address || '';
      this.port = serverInfo.port || '8096';
      this.username = serverInfo.username || '';
      this.password = serverInfo.password || '';
    }
  }

  onBackPress() {
    router.back();
    return true;
  }

  // 验证表单
  validateForm(): boolean {
    // 地址是必填项
    if (!this.address) {
      return false;
    }
    // 用户名是必填项
    if (!this.username) {
      return false;
    }
    return true;
  }

  getAddress() {
    if (this.address) {
      let finalAddr = this.address.replace("http://", "")
      finalAddr = finalAddr.replace("https://", "")
      return finalAddr
    } else {
      return this.address
    }
  }

  // 保存服务器配置
  async saveServer() {
    if (!this.validateForm()) {
      UiUtils.toast("缺少必要的信息")
      return;
    }

    // 构建登录用的数据对象
    let serverInfo = new ServerInfoData(
      'emby',
      this.serverName ? this.serverName : "Emby@" + this.getAddress(),
      this.getAddress(),
      this.port ? this.port : "8096",
      this.username,
      this.password ? this.password : '',
      this.protocol === 'HTTPS'
    )

    const loadingDialogId = DialogHelper.showLoadingDialog({
      content: "加载中…",
      fontSize: 18,
      padding: { top: 30, right: 50, bottom: 30, left: 50 },
      autoCancel: true
    })

    const response: ResponseResult = await LoginRequest.login({
      baseUrl: this.wholeAddr(),
      userName: this.username as string,
      password: this.password as string,
    })

    DialogHelper.closeDialog(loadingDialogId)

    // 登录结果处理
    if (response.errorCode === 0) {
      // 登录成功，保存服务器信息
      const loginData: AuthenticateByNameResponse = response.data as AuthenticateByNameResponse
      const accessToken = loginData.AccessToken
      if (!accessToken) {
        UiUtils.toast("登录失败");
        return;
      }
      serverInfo.accessToken = accessToken
      serverInfo.user = loginData.User
      // 判断下是否已经有了 address port username都一样的数据
      const hasSame: boolean = this.embyList.some(item => {
        return item.username === serverInfo.username && item.port === serverInfo.port && item.addr === serverInfo.addr
      })
      if (hasSame) {
        UiUtils.toast("已存在相同服务")
      } else {
        this.embyList.push(serverInfo)
        UiUtils.toast("添加成功")
        this.navPathStack.clear()
      }
    } else {
      UiUtils.toast(response.errorMsg || "登录失败，请检查用户名和密码");
    }


  }

  wholeAddr(): string {
    return this.protocol + "://" + this.getAddress() + ":" + this.port
  }

  build() {
    NavDestination() {
      Column() {
        Column() {
          // 服务器名称
          Column() {
            Row() {
              Text('名称')
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
                .width(80)

              TextInput({
                text: this.serverName,
                placeholder: '选填，自动获取名称'
              })
                .backgroundColor('#F5F5F5')
                .borderRadius(12)
                .height(48)
                .layoutWeight(1)
                .fontSize(16)
                .fontColor('#333333')
                .placeholderColor('#999999')
                .border({ width: 0 })
                .onChange((value: string) => {
                  this.serverName = value;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({top: 8, bottom: 8, left: 16, right: 16})

          // 协议选择
          Column() {
            Row() {
              Text('协议')
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
                .width(80)

              Row() {
                Text(this.protocol)
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                SymbolGlyph($r('sys.symbol.chevron_right'))
                  .fontSize(16)
                  .fontColor(['#999999'])
              }
              .backgroundColor('#F5F5F5')
              .borderRadius(12)
              .height(48)
              .layoutWeight(1)
              .justifyContent(FlexAlign.SpaceBetween)
              .alignItems(VerticalAlign.Center)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                TextPickerDialog.show({
                  range: this.protocols,
                  canLoop: false,
                  selected: this.protocols.indexOf(this.protocol),
                  onAccept: (value: TextPickerResult) => {
                    this.protocol = this.protocols[value.index as number];
                  }
                })
              })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({top: 8, bottom: 8, left: 16, right: 16})

          // 服务器地址
          Column() {
            Row() {
              Row() {
                Text('地址')
                  .fontSize(16)
                  .fontColor('#333333')
                  .fontWeight(FontWeight.Medium)

                Text(' *')
                  .fontSize(16)
                  .fontColor('#FF4444')
              }
              .width(80)

              TextInput({
                text: this.address,
                placeholder: '请输入IP或域名'
              })
                .backgroundColor('#F5F5F5')
                .borderRadius(12)
                .height(48)
                .layoutWeight(1)
                .fontSize(16)
                .fontColor('#333333')
                .placeholderColor('#999999')
                .border({ width: 0 })
                .onChange((value: string) => {
                  this.address = value;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({top: 8, bottom: 8, left: 16, right: 16})

          // 端口
          Column() {
            Row() {
              Text('端口')
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
                .width(80)

              TextInput({
                text: this.port,
                placeholder: '8096'
              })
                .backgroundColor('#F5F5F5')
                .borderRadius(12)
                .height(48)
                .layoutWeight(1)
                .fontSize(16)
                .fontColor('#333333')
                .placeholderColor('#999999')
                .border({ width: 0 })
                .type(InputType.Number)
                .onChange((value: string) => {
                  this.port = value;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({top: 8, bottom: 8, left: 16, right: 16})

          // 用户名
          Column() {
            Row() {
              Row() {
                Text('用户名')
                  .fontSize(16)
                  .fontColor('#333333')
                  .fontWeight(FontWeight.Medium)

                Text(' *')
                  .fontSize(16)
                  .fontColor('#FF4444')
              }
              .width(80)

              TextInput({
                text: this.username,
                placeholder: '必填'
              })
                .backgroundColor('#F5F5F5')
                .borderRadius(12)
                .height(48)
                .layoutWeight(1)
                .fontSize(16)
                .fontColor('#333333')
                .placeholderColor('#999999')
                .border({ width: 0 })
                .onChange((value: string) => {
                  this.username = value;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({top: 8, bottom: 8, left: 16, right: 16})

          // 密码
          Column() {
            Row() {
              Text('密码')
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
                .width(80)

              Row() {
                TextInput({
                  text: this.password,
                  placeholder: '选填'
                })
                  .backgroundColor('transparent')
                  .borderRadius(0)
                  .height(48)
                  .layoutWeight(1)
                  .fontSize(16)
                  .fontColor('#333333')
                  .placeholderColor('#999999')
                  .border({ width: 0 })
                  .type(this.isPasswordVisible ? InputType.Normal : InputType.Password)
                  .onChange((value: string) => {
                    this.password = value;
                  })
              }
              .backgroundColor('#F5F5F5')
              .borderRadius(12)
              .height(48)
              .layoutWeight(1)
              .justifyContent(FlexAlign.SpaceBetween)
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({top: 8, bottom: 8, left: 16, right: 16})

          // 连接按钮
          Button('确定')
            .width('calc(100% - 40vp)')
            .height(48)
            .backgroundColor($r('app.color.main'))
            .borderRadius(12)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Medium)
            .margin({ top: 32, left: 20, right: 20 })
            .onClick(() => {
              this.saveServer();
            })
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFFFFF')
    }
    .title('添加Emby服务器')
    .backgroundColor('#FFFFFF')
  }
}
