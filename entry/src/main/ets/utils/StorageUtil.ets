import preferences from '@ohos.data.preferences';

// 定义存储键名
class StorageKeys {
  static readonly LAST_CITY_NAME: string = 'last_city_name';
  static readonly LAST_CITY_ID: string = 'last_city_id';
  static readonly FAVORITE_CITIES: string = 'favorite_cities';
}

interface StorageInfo {
  lastCity: LastCity;
  favorites: string[];
  favoritesCount: number;
}

// 定义返回类型
interface LastCity {
  name: string;
  id: string;
}

// 极简数据库 - 使用Preferences存储
export class StorageUtil {
  private static prefs: preferences.Preferences | null = null;

  // 初始化
  private static async init(): Promise<boolean> {
    try {
      if (StorageUtil.prefs) {
        return true;
      }

      StorageUtil.prefs = await preferences.getPreferences(globalThis.context, 'weather_app');
      console.log('数据库初始化成功');
      return true;
    } catch (error) {
      console.error('数据库初始化失败:', JSON.stringify(error));
      return false;
    }
  }

  // 保存选择的城市
  static async saveSelectedCity(cityName: string, cityId: string): Promise<boolean> {
    try {
      const initSuccess = await StorageUtil.init();
      if (!initSuccess || !StorageUtil.prefs) {
        return false;
      }

      await StorageUtil.prefs.put(StorageKeys.LAST_CITY_NAME, cityName);
      await StorageUtil.prefs.put(StorageKeys.LAST_CITY_ID, cityId);
      await StorageUtil.prefs.flush();

      console.log(`保存城市: ${cityName}, ID: ${cityId}`);
      return true;
    } catch (error) {
      console.error('保存城市失败:', JSON.stringify(error));
      return false;
    }
  }

  // 获取上次选择的城市
  static async getLastCity(): Promise<LastCity> {
    try {
      const initSuccess = await StorageUtil.init();
      if (!initSuccess || !StorageUtil.prefs) {
        return { name: '北京', id: '101010100' };
      }

      const name = await StorageUtil.prefs.get(StorageKeys.LAST_CITY_NAME, '北京');
      const id = await StorageUtil.prefs.get(StorageKeys.LAST_CITY_ID, '101010100');

      // 确保返回类型正确
      return {
        name: String(name),
        id: String(id)
      };
    } catch (error) {
      console.error('获取城市失败:', JSON.stringify(error));
      return { name: '北京', id: '101010100' };
    }
  }

  // 获取所有收藏的城市
  static async getFavoriteCities(): Promise<string[]> {
    try {
      const initSuccess = await StorageUtil.init();
      if (!initSuccess || !StorageUtil.prefs) {
        return ['北京', '上海', '广州'];
      }

      const favorites = await StorageUtil.prefs.get(StorageKeys.FAVORITE_CITIES, '北京,上海,广州');

      // 确保返回的是字符串
      const favoritesStr = String(favorites);
      return favoritesStr.split(',').filter(city => city.trim() !== '');
    } catch (error) {
      console.error('获取收藏城市失败:', JSON.stringify(error));
      return ['北京', '上海', '广州'];
    }
  }

  // 添加收藏城市
  static async addFavoriteCity(cityName: string): Promise<boolean> {
    try {
      const favorites = await StorageUtil.getFavoriteCities();
      if (!favorites.includes(cityName)) {
        favorites.push(cityName);

        const initSuccess = await StorageUtil.init();
        if (!initSuccess || !StorageUtil.prefs) {
          return false;
        }

        await StorageUtil.prefs.put(StorageKeys.FAVORITE_CITIES, favorites.join(','));
        await StorageUtil.prefs.flush();
      }
      return true;
    } catch (error) {
      console.error('添加收藏失败:', JSON.stringify(error));
      return false;
    }
  }

  // 清空所有数据（可选）
  static async clearAllData(): Promise<boolean> {
    try {
      const initSuccess = await StorageUtil.init();
      if (!initSuccess || !StorageUtil.prefs) {
        return false;
      }

      await StorageUtil.prefs.clear();
      await StorageUtil.prefs.flush();
      return true;
    } catch (error) {
      console.error('清空数据失败:', JSON.stringify(error));
      return false;
    }
  }

  // 获取存储统计信息（用于调试）
  static async getStorageInfo(): Promise<StorageInfo> {
    try {
      const lastCity = await StorageUtil.getLastCity();
      const favorites = await StorageUtil.getFavoriteCities();

      return {
        lastCity,
        favorites,
        favoritesCount: favorites.length
      };
    } catch (error) {
      console.error('获取存储信息失败:', JSON.stringify(error));
      return {
        lastCity: { name: '北京', id: '101010100' },
        favorites: [],
        favoritesCount: 0
      };
    }
  }
}