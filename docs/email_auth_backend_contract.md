# 邮箱注册与登录后端接口契约

前端正式流程已改为：

1. 登录页只支持邮箱 + 密码登录。
2. 登录页保留“注册”按钮，进入邮箱注册页。
3. 注册页输入邮箱后发送邮箱验证码。
4. 用户输入验证码，再输入密码和确认密码。
5. 密码至少 6 位，两次密码一致后保存。
6. 注册成功后自动返回登录页，并回填刚注册的邮箱。

本地仍保留“模拟管理员登录”按钮，方便后端未联调时进入 App。

接口统一返回现有标准结构：

```json
{
  "code": 0,
  "msg": "success",
  "data": {}
}
```

`code` 需要等于前端 `AppConstants.successCode` 才会视为成功；未登录或 token 失效请返回 `401`。

## 1. 发送注册邮箱验证码

`POST /api/auth/register/email/code/send`

请求体：

```json
{
  "email": "user@example.com",
  "scene": "REGISTER",
  "platform": "APP",
  "clientType": "flutter",
  "deviceId": "optional-device-id",
  "appVersion": "1.0.0",
  "registerChannel": "optional-channel",
  "language": "zh-CN"
}
```

字段说明：

| 字段 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- |
| email | 是 | string | 用户邮箱，后端需做格式校验、去空格、统一大小写策略 |
| scene | 是 | string | 验证码场景，当前固定传 `REGISTER` |
| platform | 是 | string | 端类型，当前固定传 `APP` |
| clientType | 否 | string | 客户端类型，预留，如 `flutter`、`android`、`ios` |
| deviceId | 否 | string | 设备 ID，预留风控使用 |
| appVersion | 否 | string | App 版本号 |
| registerChannel | 否 | string | 注册/投放渠道 |
| language | 否 | string | 语言环境 |

成功响应：

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "emailMasked": "u***@example.com",
    "expireSeconds": 300,
    "resendSeconds": 60
  }
}
```

后端要求：

- 生成邮箱验证码，建议 6 位数字，有效期 5 分钟。
- 同一邮箱 60 秒内不可重复发送。
- 同一邮箱、IP、设备需要限流，避免邮件轰炸。
- 验证码只保存哈希或加密值，不保存明文。
- 邮件内容需要包含验证码、有效期、产品名 FlashDrama。
- 如果邮箱已注册，建议返回业务错误码和明确 `msg`，例如“邮箱已注册，请直接登录”。

## 2. 邮箱注册并设置密码

`POST /api/auth/register/email`

请求体：

```json
{
  "email": "user@example.com",
  "code": "123456",
  "password": "password123",
  "confirmPassword": "password123",
  "scene": "REGISTER",
  "platform": "APP",
  "deviceId": "optional-device-id",
  "registerChannel": "optional-channel",
  "inviteCode": "optional-invite-code",
  "appVersion": "1.0.0",
  "clientType": "flutter",
  "language": "zh-CN"
}
```

字段说明：

| 字段 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- |
| email | 是 | string | 用户邮箱 |
| code | 是 | string | 邮箱验证码 |
| password | 是 | string | 密码，前端已校验至少 6 位，后端也必须再次校验 |
| confirmPassword | 是 | string | 二次确认密码，后端必须校验与 `password` 一致 |
| scene | 是 | string | 验证码场景，当前固定传 `REGISTER` |
| platform | 是 | string | 端类型，当前固定传 `APP` |
| deviceId | 否 | string | 设备 ID |
| registerChannel | 否 | string | 注册/投放渠道 |
| inviteCode | 否 | string | 邀请码，预留 |
| appVersion | 否 | string | App 版本号 |
| clientType | 否 | string | 客户端类型 |
| language | 否 | string | 语言环境 |

成功响应：

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "userId": 10001,
    "email": "user@example.com",
    "emailMasked": "u***@example.com"
  }
}
```

后端要求：

- 校验邮箱验证码存在、未过期、未使用，并匹配 `scene=REGISTER`。
- 注册成功后验证码必须立即失效。
- 密码必须服务端加盐哈希存储，不能明文保存。
- 邮箱唯一，重复注册返回业务错误码和明确 `msg`。
- 注册成功本接口不需要返回 token，前端会自动回登录页，让用户用邮箱和密码登录。

## 3. 邮箱密码登录

`POST /api/auth/login/email`

请求体：

```json
{
  "email": "user@example.com",
  "password": "password123",
  "platform": "APP",
  "deviceId": "optional-device-id",
  "appVersion": "1.0.0",
  "clientType": "flutter",
  "language": "zh-CN"
}
```

字段说明：

| 字段 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- |
| email | 是 | string | 用户邮箱 |
| password | 是 | string | 用户密码 |
| platform | 是 | string | 端类型，当前固定传 `APP` |
| deviceId | 否 | string | 设备 ID |
| appVersion | 否 | string | App 版本号 |
| clientType | 否 | string | 客户端类型 |
| language | 否 | string | 语言环境 |

成功响应：

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "tokenName": "Authorization",
    "tokenPrefix": "Bearer",
    "tokenValue": "access-token",
    "profile": {
      "id": 10001,
      "email": "user@example.com",
      "emailMasked": "u***@example.com",
      "mobileMasked": "",
      "nickname": "闪燃用户",
      "avatarUrl": "",
      "signature": "",
      "gender": 0,
      "redFruitId": "",
      "avatarPendant": "",
      "backgroundImageUrl": "",
      "registerPlatform": "APP",
      "coinBalance": 0,
      "memberActive": false,
      "memberLevel": 0,
      "memberExpiredAt": null,
      "status": 1,
      "lastLoginAt": "2026-05-29T12:00:00+08:00"
    }
  }
}
```

后端要求：

- 校验邮箱和密码，失败时返回业务错误码和明确 `msg`。
- 登录成功返回 token 和用户资料。
- token 字段前端兼容 `tokenValue`、`token`、`accessToken`，推荐 `tokenValue`。
- 用户资料字段前端兼容 `profile`、`user`、`userInfo`，推荐 `profile`。
- 请返回 `emailMasked`，前端个人页会优先展示邮箱账号。

## 4. 发送重置密码邮箱验证码

`POST /api/auth/password/email/code/send`

请求体：

```json
{
  "email": "user@example.com",
  "scene": "RESET_PASSWORD",
  "platform": "APP",
  "clientType": "flutter",
  "deviceId": "optional-device-id",
  "appVersion": "1.0.0",
  "language": "zh-CN"
}
```

成功响应：

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "emailMasked": "u***@example.com",
    "expireSeconds": 300,
    "resendSeconds": 60
  }
}
```

后端要求：

- 邮箱不存在时建议返回明确业务错误，例如“邮箱未注册”。
- 验证码场景固定为 `RESET_PASSWORD`，不要和注册验证码混用。
- 复用现有邮箱发送能力即可，注意 60 秒重发限制和频控。

## 5. 邮箱验证码重置密码

`POST /api/auth/password/email/reset`

请求体：

```json
{
  "email": "user@example.com",
  "code": "123456",
  "password": "newPassword123",
  "confirmPassword": "newPassword123",
  "scene": "RESET_PASSWORD",
  "platform": "APP",
  "deviceId": "optional-device-id",
  "appVersion": "1.0.0",
  "clientType": "flutter",
  "language": "zh-CN"
}
```

成功响应：

```json
{
  "code": 0,
  "msg": "success",
  "data": {}
}
```

后端要求：

- 校验邮箱存在、验证码有效、未过期、未使用，并匹配 `scene=RESET_PASSWORD`。
- 校验 `password` 与 `confirmPassword` 一致。
- 密码保存为加盐哈希，重置成功后验证码立即失效。
- 如有登录态/token 体系，建议重置后使该用户旧 token 失效。
