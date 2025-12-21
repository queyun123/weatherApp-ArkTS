import http from '@ohos.net.http';
// 导入必要的接口和常量
// 修改导入语句，添加明确的文件后缀
import { WeatherResponse, CityResponse, CityInfo, WeatherNow, WeatherApiResponse  } from '../model/WeatherData';
import { WEATHER_CONFIG } from '../utils/Constants';

// 保留原有基础响应类型（兼容基础请求）
interface BaseResponse<T> {
  code: string;
  data: T;
  refer?: ReferInfo;
}

interface ReferInfo {
  sources?: string[];
  license?: string[];
}

export class HttpUtil {
  // ===================== 基础GET请求（优化版） =====================
  static async get<T>(url: string): Promise<BaseResponse<T> | null> {
    console.log('HTTP GET 请求URL:', url);
    const httpRequest = http.createHttp();

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: 10000, // 10秒连接超时
        readTimeout: 10000     // 10秒读取超时
      });

      // 状态码非200直接返回null
      if (response.responseCode !== 200) {
        console.error('HTTP请求失败，状态码:', response.responseCode);
        return null;
      }

      // 解析JSON响应
      const result = JSON.parse(response.result.toString()) as BaseResponse<T>;
      console.log('HTTP响应数据:', result);
      return result;
    } catch (error) {
      console.error('HTTP请求异常:', JSON.stringify(error));
      return null;
    } finally {
      // 销毁请求实例，释放资源
      httpRequest.destroy();
    }
  }

  // ===================== 业务方法：根据城市ID获取天气 =====================
  static async getWeatherByCityId(cityId: string): Promise<WeatherResponse> {
    const requestUrl = `${WEATHER_CONFIG.BASE_URL}?location=${cityId}&key=${WEATHER_CONFIG.API_KEY}`;

    try {
      const response = await HttpUtil.get<WeatherApiResponse>(requestUrl);
      if (response?.code === '200' && response.data?.now) {
        return {
          code: response.code,
          updateTime: response.data.updateTime,
          now: response.data.now
        };
      }
    } catch (error) {
      console.error('天气数据请求异常:', error);
    }

    // 返回完整的模拟数据
    return {
      code: '200',
      updateTime: new Date().toISOString().replace('Z', '+08:00'),
      now: {
        temp: '25',
        text: '晴',
        humidity: '60',
        windDir: '南风',
        windScale: '2',
        icon: '100'
      }
    };
  }

  // ===================== 业务方法：根据城市名搜索城市 =====================
  static async searchCitiesByName(cityName: string): Promise<CityInfo[]> {
    // 1. 空名称直接返回空数组
    if (!cityName.trim()) {
      return [];
    }

    // 2. 构建URL并修复&符号转义
    const requestUrl = `${WEATHER_CONFIG.CITY_URL}?location=${encodeURIComponent(cityName)}&key=${WEATHER_CONFIG.API_KEY}`;

    // 3. 发起GET请求（使用正确的泛型参数）
    const response = await HttpUtil.get<CityResponse>(requestUrl);

    // 4. 处理有效响应
    if (response?.code === '200' && Array.isArray(response.data?.location)) {
      return response.data.location
        .map(city => ({
          name: city.name || '',  // 确保符合CityInfo接口
          id: city.id || ''
        }as CityInfo))
        .filter(city => city.name && city.id); // 过滤无效条目
    }

    // 5. 异常情况返回空数组
    console.warn('城市搜索API失败，返回空结果');
    return [];
  }
}