import { HttpUtil } from '../utils/HttpUtil';
import { WEATHER_CONFIG, getWeatherIcon, DEFAULT_CITIES } from '../utils/Constants';
import { WeatherNow, CityInfo } from '../model/WeatherData';
//import { Axis } from '@ohos/ui_kit';

@Entry
@Component
struct Index {
  @State currentCity: string = '北京';
  @State cityId: string = '101010100';
  @State temperature: string = '--';
  @State weatherText: string = '加载中...';
  @State humidity: string = '--';
  @State wind: string = '--';
  @State icon: string = '🌤️';
  @State isLoading: boolean = true;
  @State updateTime: string = '';

  onPageShow() {
    console.log('页面显示，加载天气数据');
    this.loadWeatherData();
  }

  async loadWeatherData() {
    this.isLoading = true;

    // 使用模拟数据（避免API问题）
    this.setMockData();
    this.isLoading = false;

    // 如果要使用真实API，取消注释下面代码
    /*
    try {
      const url = `${WEATHER_CONFIG.BASE_URL}?location=${this.cityId}&key=${WEATHER_CONFIG.API_KEY}`;
      const data = await HttpUtil.get(url);

      if (data && data.code === '200') {
        this.temperature = data.now.temp;
        this.weatherText = data.now.text;
        this.humidity = data.now.humidity + '%';
        this.wind = data.now.windDir + ' ' + data.now.windScale + '级';
        this.icon = getWeatherIcon(data.now.text);
        this.updateTime = new Date().toLocaleTimeString().substring(0, 5);
      } else {
        this.setMockData();
      }
    } catch (error) {
      console.error('获取天气异常:', error);
      this.setMockData();
    }

    this.isLoading = false;
    */
  }

  setMockData() {
    console.log('使用模拟数据');
    this.temperature = '24';
    this.weatherText = '晴';
    this.humidity = '65%';
    this.wind = '东南风 2级';
    this.icon = '☀️';
    this.updateTime = new Date().toLocaleTimeString().substring(0, 5);
  }

  switchCity(cityName: string, cityId: string) {
    console.log('切换城市:', cityName, cityId);
    this.currentCity = cityName;
    this.cityId = cityId;
    this.loadWeatherData();
  }

  build() {
    Column({ space: 0 }) {
      // 顶部标题栏
      Row() {
        Text('天气助手')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width('100%')
      .height(60)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#4A90E2')

      Scroll() {
        Column({ space: 20 }) {
          // 当前城市和更新时间
          Row() {
            Text(this.currentCity)
              .fontSize(20)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')

            Blank()

            if (this.updateTime) {
              Text(`更新: ${this.updateTime}`)
                .fontSize(12)
                .fontColor('#666666')
            }
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
          .margin({ top: 20 })

          // 天气卡片
          Column({ space: 15 }) {
            if (this.isLoading) {
              Column() {
                LoadingProgress()
                  .width(50)
                  .height(50)
                  .color('#4A90E2')
                Text('加载天气中...')
                  .margin({ top: 10 })
                  .fontColor('#666666')
              }
              .width('100%')
              .height(300)
              .justifyContent(FlexAlign.Center)
            } else {
              Text(this.icon)
                .fontSize(100)
                .textAlign(TextAlign.Center)
                .margin({ top: 10 })

              Text(`${this.temperature}°C`)
                .fontSize(56)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .textAlign(TextAlign.Center)

              Text(this.weatherText)
                .fontSize(20)
                .fontColor('#666666')
                .textAlign(TextAlign.Center)

              Row({ space: 40 }) {
                Column({ space: 5 }) {
                  Text('湿度')
                    .fontSize(14)
                    .fontColor('#666666')
                  Text(this.humidity)
                    .fontSize(20)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#4A90E2')
                }

                Column({ space: 5 }) {
                  Text('风力')
                    .fontSize(14)
                    .fontColor('#666666')
                  Text(this.wind)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#4A90E2')
                }
              }
              .margin({ top: 30 })
            }
          }
          .width('90%')
          .padding(30)
          .backgroundColor('#FFFFFF')
          .borderRadius(24)
          .shadow({ radius: 15, color: '#00000020' })
          .alignItems(HorizontalAlign.Center)

          // 热门城市快速切换 - 用Row替代Flow
          Column({ space: 15 }) {
            Text('热门城市')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ left: 20 })

            // 使用Row和Scroll替代Flow
            Scroll() {
              Row({ space: 10 }) {
                ForEach(DEFAULT_CITIES, (city: CityInfo) => {
                  Button(city.name, { type: ButtonType.Normal })
                    .fontSize(16)
                    .backgroundColor(this.currentCity === city.name ? '#E3F2FD' : '#F5F5F5')
                    .fontColor(this.currentCity === city.name ? '#4A90E2' : '#333333')
                    .border({
                      width: this.currentCity === city.name ? 1 : 0,
                      color: '#4A90E2'
                    })
                    .borderRadius(20)
                    .padding({ left: 20, right: 20 })
                    .onClick(() => {
                      this.switchCity(city.name, city.id);
                    })
                })
              }
              .padding({ left: 20, right: 20 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .width('100%')
              .height(50)
          }
          .width('100%')

          // 未来几天预报
          Column({ space: 15 }) {
            Text('未来几天')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ left: 20 })

            Row({ space: 10 }) {
              this.ForecastItem('周二', '☀️', '25°')
              this.ForecastItem('周三', '⛅', '23°')
              this.ForecastItem('周四', '🌧️', '20°')
              this.ForecastItem('周五', '☁️', '22°')
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceEvenly)
            .padding({ left: 15, right: 15 })
          }
          .width('100%')

          // 天气建议 - 移除图片引用
          Column({ space: 10 }) {
            Row() {
              // 使用文本替代图片
              Text('💡')
                .fontSize(20)
                .margin({ right: 10 })

              Text('温馨提示')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
            }
            .alignSelf(ItemAlign.Start)
            .margin({ left: 20 })

            Text(this.getWeatherTip())
              .fontSize(14)
              .fontColor('#666666')
              .textAlign(TextAlign.Start)
              .padding({ left: 20, right: 20 })
          }
          .width('90%')
          .padding(20)
          .backgroundColor('#E8F4FD')
          .borderRadius(16)
          .margin({ bottom: 30 })
        }
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F8FAFF')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ForecastItem(day: string, icon: string, temp: string) {
    Column({ space: 8 }) {
      Text(day)
        .fontSize(14)
        .fontColor('#666666')
      Text(icon)
        .fontSize(28)
      Text(temp)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
    }
    .width(70)
    .padding(15)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
  }

  getWeatherTip(): string {
    if (this.weatherText.includes('雨')) {
      return '今天有雨，出门请记得带伞，注意行车安全。';
    } else if (this.weatherText.includes('晴')) {
      return '天气晴朗，适合户外活动，注意防晒和补水。';
    } else if (this.weatherText.includes('云')) {
      return '多云天气，气温适宜，适合外出散步。';
    } else if (this.weatherText.includes('风')) {
      return '今天风力较大，请注意防风。';
    } else if (this.weatherText.includes('雪')) {
      return '今天有雪，请注意防寒保暖。';
    } else {
      return '天气状况良好，祝您有愉快的一天！';
    }
  }
}