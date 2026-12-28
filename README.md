# 本地生活种草社区（Local Life Community）

基于 Spring Boot 3.2 + Spring Cloud Alibaba 2023 + Redis Lua + RocketMQ + MinIO 构建的本地生活团购与探店种草社区后端（配合复用现有 Python `ai-service` 实现导购问答）。

完整需求与架构设计见 [docs/需求与设计定稿.md](docs/需求与设计定稿.md)。

---

## 一、目录规划

```text
D:\local-life/
├─ pom.xml                     根 POM（锁定 JDK 17 / Boot 3.2.5 / Cloud Alibaba 2023.0.1.0）
├─ docs/
│  └─ 需求与设计定稿.md         v1.1 需求、库表、状态机、并发与接口契约
├─ docker/
│  ├─ docker-compose.yml       MySQL 8 / Redis / Nacos 2 / RocketMQ 5 / MinIO
│  ├─ .env.example             端口与密钥模板（默认避开本机 3306 / 6379 / 6380）
│  ├─ rocketmq/broker.conf     含 brokerIP1=127.0.0.1，保证宿主机 IDEA 直连可达
│  └─ sql/
│     ├─ 00-databases.sql      创建 ai_user / ai_content / ai_trade 三库
│     ├─ 01-schema.sql         全部核心表结构与唯一索引
│     └─ 02-seed.sql           默认管理员、测试商家与套餐种子数据
├─ common-core/                统一返回体 Result<T>、业务异常 BizException 与错误码
└─ m0-seckill-demo/            M0 阶段练习模块（手写 Redis Lua + RocketMQ 最小秒杀闭环）
```

---

## 二、M0 环境启动步骤

### 1. 启动中间件

1. 先确保本机已启动 **Docker Desktop**。
2. 复制环境变量模板并启动容器：

```powershell
cd docker
Copy-Item .env.example .env
docker compose up -d
docker compose ps
```

默认端口分配（刻意避开了常用本地 `3306` / `6379` / `6380` 端口，可在 `docker/.env` 调整）：

| 中间件 | 默认宿主机端口 | 控制台 / 账号 |
|---|---|---|
| MySQL 8.0 | `3307`（映射容器 `3306`） | `root / local_life_123`（首次启动自动建三库与表） |
| Redis 7 | `6381`（映射容器 `6379`） | 无密码（本地开发） |
| Nacos 2.3 | `8848`（HTTP）/ `9848`（gRPC） | `http://localhost:8848/nacos` |
| RocketMQ 5.1 | `9876`（NameSrv）/ `10911`（Broker） | 控制台 `http://localhost:8088` |
| MinIO | `9000`（API）/ `9001`（Console） | `http://localhost:9001`（`minioadmin / minioadmin123`） |

---

## 三、M0 你必须亲手敲的 4 个最小验证文件

不要让 AI 代写下面这 4 块代码，请在 IDEA 打开 `m0-seckill-demo` 模块亲自手写并单步 Debug 跑通：

1. **`src/main/resources/lua/seckill.lua`**：
   - 使用 `HGETALL` / `HMGET` 读取 `seckill:item:{appId}` 校验 `status == 'LIVE'` 且 `nowMs` 位于 `[startTime, endTime)`；
   - 校验 `seckill:stock:{appId} > 0` 与 `SISMEMBER seckill:users:{appId} userId == 0`；
   - 原子执行 `DECR` 与 `SADD`，返回 `0`（成功）或约定错误码（未开始 / 已结束 / 已售罄 / 已抢过）。
2. **`src/main/resources/lua/seckill_rollback.lua`**：
   - 当 RocketMQ 发送异常时执行 `INCR` 回补库存并 `SREM` 移除用户资格。
3. **`SeckillDemoController.java`**：
   - `/demo/seckill/preheat/{appId}`：把场次时间窗、状态、库存写入 Redis；
   - `/demo/seckill/grab/{appId}`：执行 Lua → 成功则 `rocketMQTemplate.syncSend("seckill-order", ...)` → 发送失败在 `catch` 里调用 `seckill_rollback.lua` 补偿；
   - 同时发送延迟消息（DelayLevel=16 或定时 15 分钟）模拟超时关单。
4. **`SeckillOrderConsumer.java`**：
   - `@RocketMQMessageListener` 消费 `seckill-order`，向 `ai_trade.orders` 建单并捕获 `DuplicateKeyException` 验证幂等；
   - 自己写一段多线程测试或 JMeter 压测 `100` 并发抢 `10` 件库存，核对 MySQL 订单数 == `10`、Redis 剩余库存 == `0`。

跑通 M0 后，再按 `docs/需求与设计定稿.md` 的 **M1 → M2 → M3** 顺序进入正式业务模块开发。
