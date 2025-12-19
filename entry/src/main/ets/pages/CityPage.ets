import { DEFAULT_CITIES } from '../utils/Constants';
import { CityInfo } from '../model/WeatherData';
import router from '@ohos.router';

@Component
struct CityPage {
  @State searchText: string = '';
  @State cityList: CityInfo[] = DEFAULT_CITIES;

  backToHome() {
    router.back();
  }

  selectCity(cityName: string, cityId: string) {
    // 使用本地存储传递数据
    AppStorage.setOrCreate<string>('selectedCity', cityName);
    AppStorage.setOrCreate<string>('selectedCityId', cityId);

    console.log('选择了城市:', cityName, cityId);
    this.backToHome();
  }

  build() {
    Column({ space: 0 }) {
      // 顶部标题栏
      Row() {
        Button() {
          // 使用文本替代图片
          Text('←')
            .fontSize(24)
            .fontColor('#333333')
        }
        .type(ButtonType.Circle)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.backToHome();
        })

        Text('选择城市')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 占位
        Button() {
          Text('←')
            .fontSize(24)
            .fontColor('#333333')
            .opacity(0)
        }
        .type(ButtonType.Circle)
        .backgroundColor(Color.Transparent)
        .enabled(false)
      }
      .width('100%')
      .height(60)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      // 搜索框
      Row() {
        TextInput({ placeholder: '搜索城市...' })
          .placeholderFont({ size: 16 })
          .fontSize(16)
          .height(50)
          .width('100%')
          .backgroundColor('#F5F5F5')
          .padding({ left: 20, right: 20 })
          .borderRadius(25)
          .onChange((value: string) => {
            this.searchText = value;
          })
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#FFFFFF')

      // 热门城市 - 使用Grid替代Flow
      Column({ space: 15 }) {
        Text('热门城市')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
          .margin({ left: 20 })

        // 使用Grid布局
        Grid() {
          ForEach(this.cityList, (city: CityInfo) => {
            GridItem() {
              Button(city.name, { type: ButtonType.Normal })
                .fontSize(16)
                .backgroundColor('#F0F8FF')
                .fontColor('#4A90E2')
                .border({ width: 1, color: '#4A90E280' })
                .borderRadius(20)
                .padding({ left: 25, right: 25 })
                .onClick(() => {
                  this.selectCity(city.name, city.id);
                })
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .rowsTemplate('1fr 1fr 1fr')
        .columnsGap(15)
        .rowsGap(15)
        .width('100%')
        .padding({ left: 20, right: 20 })
      }
      .width('100%')
      .margin({ top: 20 })

      // 分割线
      Divider()
        .strokeWidth(1)
        .color('#EEEEEE')
        .margin({ top: 30, bottom: 20 })

      // 搜索结果或提示
      if (this.searchText) {
        Column() {
          Text(`搜索: "${this.searchText}"`)
            .fontSize(16)
            .fontColor('#666666')
            .margin({ bottom: 20 })

          Text('搜索功能需要调用城市搜索API')
            .fontSize(14)
            .fontColor('#999999')
            .textAlign(TextAlign.Center)
            .width('100%')
        }
        .width('100%')
        .padding(30)
      } else {
        Column() {
          // 使用文本替代图片
          Text('🏙️')
            .fontSize(60)
            .margin({ bottom: 20 })

          Text('选择上方热门城市')
            .fontSize(16)
            .fontColor('#666666')
            .margin({ bottom: 10 })

          Text('或输入城市名搜索')
            .fontSize(14)
            .fontColor('#999999')
        }
        .width('100%')
        .height(300)
        .justifyContent(FlexAlign.Center)
      }

      // 底部提示
      Text('使用和风天气API提供数据')
        .fontSize(12)
        .fontColor('#CCCCCC')
        .margin({ top: 30, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8FAFF')
  }
}