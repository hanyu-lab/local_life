-- 初始化管理员、测试商家与样例套餐（密码均为 123456 的 BCrypt 占位哈希，M1 实现登录时可按实际加密替换）
USE `ai_user`;

INSERT INTO `user` (`id`, `username`, `phone`, `password_hash`, `nickname`, `role`, `status`)
VALUES
  (1, 'admin', '13800000001', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '平台管理员', 'ADMIN', 1),
  (2, 'merchant01', '13800000002', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '云顶咖啡主理人', 'MERCHANT', 1),
  (3, 'user01', '13800000003', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '探店小鹿', 'USER', 1)
ON DUPLICATE KEY UPDATE `nickname` = VALUES(`nickname`);

USE `ai_trade`;

INSERT INTO `shop` (`id`, `owner_id`, `name`, `category`, `area`, `address`, `phone`, `open_time`, `status`)
VALUES
  (101, 2, 'Cloud Nine 手冲咖啡馆', '咖啡', '中街商圈', '沈阳市沈河区中街路88号', '024-88886666', '09:00-22:00', 'OPEN')
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`);

INSERT INTO `product` (`id`, `shop_id`, `title`, `description`, `category`, `type`, `original_price`, `price`, `stock`, `per_user_limit`, `rules`, `use_time_desc`, `status`)
VALUES
  (1001, 101, '双人精品手冲+提拉米苏下午茶套餐', '含手冲咖啡2杯+现做提拉米苏1份', '咖啡', 'PACKAGE', 98.00, 58.00, 100, 5, '免预约，每桌限用1张，不兑现不找零', '周一至周日 10:00-21:00 可用，购买后30天内有效', 'ON')
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`);

INSERT INTO `seckill_campaign` (`id`, `title`, `description`, `signup_start`, `signup_end`, `status`, `created_by`)
VALUES
  (2001, '周末超值咖啡秒杀节', '本地生活精选门店限时1元/9.9元秒杀', '2026-12-20 00:00:00', '2026-12-31 23:59:59', 'SIGNUP', 1)
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`);

INSERT INTO `seckill_application` (`id`, `campaign_id`, `shop_id`, `product_id`, `seckill_price`, `seckill_stock`, `remark`, `status`, `start_time`, `end_time`, `reviewer_id`)
VALUES
  (3001, 2001, 101, 1001, 9.90, 20, 'M0 秒杀联调测试场次', 'LIVE', '2026-12-20 00:00:00', '2027-01-31 23:59:59', 1)
ON DUPLICATE KEY UPDATE `status` = VALUES(`status`);
