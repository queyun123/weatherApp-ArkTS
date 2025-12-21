import { HttpUtil } from '../utils/HttpUtil';
import { StorageUtil } from '../utils/StorageUtil';
import { WEATHER_CONFIG, getWeatherIcon, DEFAULT_CITIES } from '../utils/Constants';
import { WeatherNow, CityInfo } from '../model/WeatherData';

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
  @State windScale: string = '';

  // 页面显示时加载数据
  async onPageShow() {
    console.log('页面显示，加载天气数据');

    // 1. 从本地存储加载上次选择的城市
    await this.loadLastCity();

    // 2. 加载天气数据
    await this.loadWeatherData();
  }

  // 从本地存储加载上次选择的城市
  async loadLastCity() {
    try {
      const lastCity = await StorageUtil.getLastCity();
      if (lastCity) {
        this.currentCity = lastCity.name;
        this.cityId = lastCity.id;
        console.log('从存储加载城市:', lastCity);
      }
    } catch (error) {
      console.error('加载存储城市失败:', JSON.stringify(error));
    }
  }

  // 加载天气数据（使用新的HttpUtil）
  async loadWeatherData() {
    this.isLoading = true;

    try {
      console.log('开始获取天气数据，城市ID:', this.cityId);

      // 使用新的HttpUtil获取天气数据
      const weatherData = await HttpUtil.getWeatherByCityId(this.cityId);

      if (weatherData && weatherData.code === '200') {
        console.log('天气数据获取成功:', weatherData);

        // 更新UI状态
        this.temperature = weatherData.now.temp;
        this.weatherText = weatherData.now.text;
        this.humidity = weatherData.now.humidity + '%';
        this.wind = weatherData.now.windDir;
        this.windScale = weatherData.now.windScale;
        this.icon = getWeatherIcon(weatherData.now.text);

        // 格式化更新时间
        if (weatherData.updateTime) {
          const timePart = weatherData.updateTime.split('T')[1];
          if (timePart) {
            this.updateTime = timePart.substring(0, 5);
          } else {
            this.updateTime = new Date().toLocaleTimeString().substring(0, 5);
          }
        } else {
          this.updateTime = new Date().toLocaleTimeString().substring(0, 5);
        }

        // 保存当前城市到存储
        await this.saveCurrentCity();

      } else {
        console.error('天气数据格式错误');
        this.setMockData();
      }
    } catch (error) {
      console.error('获取天气数据异常:', JSON.stringify(error));
      this.setMockData();
    }

    this.isLoading = false;
  }

  // 模拟数据（备用方案）
  setMockData() {
    console.log('使用模拟数据');
    this.temperature = '24';
    this.weatherText = '晴';
    this.humidity = '65%';
    this.wind = '东南风';
    this.windScale = '2';
    this.icon = '☀️';
    this.updateTime = new Date().toLocaleTimeString().substring(0, 5);
  }

  // 切换城市
  async switchCity(cityName: string, cityId: string) {
    console.log('切换城市:', cityName, cityId);

    // 更新状态
    this.currentCity = cityName;
    this.cityId = cityId;

    // 保存到本地存储
    await StorageUtil.saveSelectedCity(cityName, cityId);

    // 重新加载天气数据
    await this.loadWeatherData();
  }

  // 保存当前城市到存储
  async saveCurrentCity() {
    try {
      await StorageUtil.saveSelectedCity(this.currentCity, this.cityId);
      console.log('城市已保存到存储');
    } catch (error) {
      console.error('保存城市失败:', JSON.stringify(error));
    }
  }

  // 搜索城市（如果需要的话）
  async searchCity(cityName: string) {
    try {
      const cities = await HttpUtil.searchCitiesByName(cityName);
      if (cities && cities.length > 0) {
        // 这里可以处理搜索结果，比如跳转到选择页面
        console.log('搜索到城市:', cities);
        return cities;
      }
    } catch (error) {
      console.error('搜索城市失败:', JSON.stringify(error));
    }
    return [];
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
                  Text(`${this.wind} ${this.windScale}级`)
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

          // 热门城市快速切换
          Column({ space: 15 }) {
            Text('热门城市')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ left: 20 })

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

          // 天气建议
          Column({ space: 10 }) {
            Row() {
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

          // 测试按钮（可选，调试用）
          Row({ space: 20 }) {
            Button('测试存储', { type: ButtonType.Normal })
              .width(120)
              .height(40)
              .backgroundColor('#F0F8FF')
              .fontColor('#4A90E2')
              .onClick(async () => {
                const city = await StorageUtil.getLastCity();
                console.log('当前存储的城市:', city);
              })

            Button('清空存储', { type: ButtonType.Normal })
              .width(120)
              .height(40)
              .backgroundColor('#FFE4E4')
              .fontColor('#FF6B6B')
              .onClick(async () => {
                await StorageUtil.clearAllData();
                console.log('存储已清空');
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 20 })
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
    const text = this.weatherText;
    if (text.includes('雨')) {
      return '今天有雨，出门请记得带伞，注意行车安全。';
    } else if (text.includes('晴')) {
      return '天气晴朗，适合户外活动，注意防晒和补水。';
    } else if (text.includes('云')) {
      return '多云天气，气温适宜，适合外出散步。';
    } else if (text.includes('风')) {
      return '今天风力较大，请注意防风。';
    } else if (text.includes('雪')) {
      return '今天有雪，请注意防寒保暖。';
    } else {
      return '天气状况良好，祝您有愉快的一天！';
    }
  }
}