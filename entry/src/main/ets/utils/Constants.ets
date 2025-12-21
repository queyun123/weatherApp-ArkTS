// 定义接口
interface WeatherConfig {
  API_KEY: string;
  BASE_URL: string;
  CITY_URL: string;
}

interface CityInfo {
  name: string;
  id: string;
}

type WeatherIconMap = Record<string, string>;

// 常量声明
export const WEATHER_CONFIG: WeatherConfig = {
  // 1. 确认Key：请使用控制台显示的“凭据ID”，通常是纯字母数字
  API_KEY: 'fa950eb2e10d40e7bb837cc0bbc2bdfb',
  // 2. 核心修改：将基础API域名改为你的个人API Host
  BASE_URL: 'https://n94ewtd9t9.re.qweatherapi.com/v7/weather/now',
  // 3. 同步修改：地理信息查询的域名也需要更换
  CITY_URL: 'https://n94ewtd9t9.re.qweatherapi.com/v2/city/lookup'
};

// 天气图标映射
export const WEATHER_ICONS: WeatherIconMap = {
  '晴': '☀️',
  '多云': '⛅',
  '阴': '☁️',
  '少云': '🌤️',
  '晴间多云': '🌥️',
  '小雨': '🌦️',
  '中雨': '🌧️',
  '大雨': '💧',
  '暴雨': '🌨️',
  '雪': '❄️',
  '阵雪': '🌨️',
  '雾': '🌫️',
  '风': '💨',
  '雷阵雨': '⛈️'
};

// 默认城市列表
export const DEFAULT_CITIES: CityInfo[] = [
  { name: '北京', id: '101010100' },
  { name: '上海', id: '101020100' },
  { name: '广州', id: '101280101' },
  { name: '深圳', id: '101280601' },
  { name: '杭州', id: '101210101' }
];

// 获取天气图标
export function getWeatherIcon(weatherText: string): string {
  const iconKeys = Object.keys(WEATHER_ICONS);
  for (let i = 0; i < iconKeys.length; i++) {
    const key = iconKeys[i];
    if (weatherText.includes(key)) {
      return WEATHER_ICONS[key];
    }
  }
  return '🌤️';
}