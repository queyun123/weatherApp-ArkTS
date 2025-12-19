import http from '@ohos.net.http';

// 定义响应类型
interface BaseResponse {
  code: string;
  data?: WeatherData;
  refer?: ReferInfo; // 避免对象字面量类型
}

interface ReferInfo {
  sources?: string[];
  license?: string[];
}

interface WeatherData {
  temp?: number;
  text?: string;
  obsTime?: string;
  humidity?: string;
  windDir?: string;
}

export class HttpUtil {
  // GET请求
  static async get(url: string): Promise<BaseResponse | null> {
    console.log('请求URL:', url);

    let httpRequest = http.createHttp();

    try {
      let response = await httpRequest.request(
        url,
        {
          method: http.RequestMethod.GET,
          connectTimeout: 10000,
          readTimeout: 10000
        }
      );

      console.log('响应状态码:', response.responseCode);

      if (response.responseCode === 200) {
        return JSON.parse(response.result.toString()) as BaseResponse;
      } else {
        console.error('HTTP错误:', response.responseCode);
        return null;
      }
    } catch (error) {
      console.error('请求失败:', JSON.stringify(error));
      return null;
    } finally {
      httpRequest.destroy();
    }
  }
}