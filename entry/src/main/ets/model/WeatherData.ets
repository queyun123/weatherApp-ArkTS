// 天气数据接口
export interface WeatherNow {
  temp: string;       // 温度
  text: string;       // 天气描述
  humidity: string;   // 湿度
  windDir: string;    // 风向
  windScale: string;  // 风力等级
  icon: string;       // 天气图标代码
}

// 城市信息接口
export interface CityInfo {
  name: string;
  id: string;
}

export interface WeatherApiResponse {
  now: WeatherNow;
  updateTime: string;
}

// API响应格式
export interface WeatherResponse {
  code: string;
  updateTime: string;
  now: WeatherNow;
}

export interface CityResponse {
  code: string;
  location: LocationInfo[];
  refer?: ReferInfo;
}

export interface LocationInfo {
  name: string;
  id: string;
  adm2?: string;
  country?: string;
}

interface ReferInfo {
  sources: string[];
  license: string[];
}

export interface CitySearchResponse {
  location: CityInfo[];
}

