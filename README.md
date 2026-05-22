# Flash Drama App

Flutter iOS/Android 双端短剧 APP 前端框架，按 `core / utils / models / api / providers / pages / widgets` 分层组织。

## 运行

```bash
flutter pub get
flutter run
```

默认后端地址在 `lib/core/constants/app_constants.dart`：

- Android 模拟器：`http://10.0.2.2:8080`
- iOS 模拟器/桌面调试：`http://127.0.0.1:8080`

也可以运行时覆盖：

```bash
flutter run --dart-define=API_BASE_URL=http://你的后端域名
```

## 后端对接入口

- 接口路径集中在 `lib/api/api_paths.dart`
- Dio 封装在 `lib/core/network/dio_client.dart`
- `code / msg / data` 标准结构解析在 `lib/core/network/api_response.dart`
- 字段兼容读取在 `lib/utils/json_reader.dart`
- 短剧、剧集、用户、分类等实体在 `lib/models`

当前已按后端现有接口预设：

- `GET /api/dramas/home`
- `GET /api/dramas`
- `GET /api/dramas/{id}`
- `GET /api/dramas/{id}/episodes`
- `GET /api/categories`
- `POST /api/auth/sms/send`
- `POST /api/auth/login/sms`
- `GET /api/user/me`

收藏、历史、播放地址接口已预留在 `api_paths.dart`，后端路径不一致时优先只改这个文件。
