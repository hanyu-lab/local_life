-- ============================================================
-- 1. 用户域：ai_user
-- ============================================================
USE `ai_user`;

CREATE TABLE IF NOT EXISTS `user` (
  `id`            BIGINT       NOT NULL COMMENT '主键ID',
  `username`      VARCHAR(32)  NULL COMMENT '账号（可选，唯一）',
  `phone`         VARCHAR(20)  NOT NULL COMMENT '手机号（唯一）',
  `password_hash` VARCHAR(100) NOT NULL COMMENT 'BCrypt 密码哈希',
  `nickname`      VARCHAR(64)  NOT NULL DEFAULT '' COMMENT '昵称',
  `avatar`        VARCHAR(255) NULL COMMENT '头像URL',
  `bio`           VARCHAR(255) NULL COMMENT '个人简介',
  `role`          VARCHAR(20)  NOT NULL DEFAULT 'USER' COMMENT 'USER / MERCHANT / ADMIN',
  `status`        TINYINT      NOT NULL DEFAULT 1 COMMENT '1=正常 0=禁用',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_phone` (`phone`),
  UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

CREATE TABLE IF NOT EXISTS `user_follow` (
  `id`             BIGINT   NOT NULL COMMENT '主键ID',
  `user_id`        BIGINT   NOT NULL COMMENT '关注发起者',
  `follow_user_id` BIGINT   NOT NULL COMMENT '被关注者',
  `created_at`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_follow` (`user_id`, `follow_user_id`),
  KEY `idx_follow_user` (`follow_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户关注表';

CREATE TABLE IF NOT EXISTS `merchant_apply` (
  `id`            BIGINT       NOT NULL COMMENT '主键ID',
  `user_id`       BIGINT       NOT NULL COMMENT '申请用户ID',
  `shop_name`     VARCHAR(100) NOT NULL COMMENT '店铺名称',
  `category`      VARCHAR(32)  NOT NULL COMMENT '品类：美食/咖啡/影院/洗车/健身/亲子',
  `contact_name`  VARCHAR(50)  NOT NULL COMMENT '联系人',
  `contact_phone` VARCHAR(20)  NOT NULL COMMENT '联系电话',
  `license_img`   VARCHAR(255) NOT NULL COMMENT '营业执照图URL',
  `description`   VARCHAR(500) NULL COMMENT '店铺简介',
  `status`        VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / APPROVED / REJECTED',
  `reject_reason` VARCHAR(255) NULL COMMENT '驳回原因',
  `reviewer_id`   BIGINT       NULL COMMENT '审核管理员ID',
  `reviewed_at`   DATETIME     NULL COMMENT '审核时间',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_apply_user_status` (`user_id`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='商家入驻申请表';

-- ============================================================
-- 2. 内容域：ai_content
-- ============================================================
USE `ai_content`;

CREATE TABLE IF NOT EXISTS `note` (
  `id`            BIGINT       NOT NULL COMMENT '主键ID',
  `user_id`       BIGINT       NOT NULL COMMENT '作者用户ID',
  `title`         VARCHAR(100) NOT NULL COMMENT '标题',
  `content`       TEXT         NOT NULL COMMENT '正文',
  `cover_url`     VARCHAR(255) NULL COMMENT '封面图URL',
  `video_url`     VARCHAR(255) NULL COMMENT '视频URL（0-1个mp4）',
  `product_id`    BIGINT       NULL COMMENT '挂载团购套餐ID（可空）',
  `area_text`     VARCHAR(64)  NULL COMMENT '商圈/地点文字',
  `status`        VARCHAR(20)  NOT NULL DEFAULT 'PUBLISHED' COMMENT 'PUBLISHED / HIDDEN / DELETED',
  `like_count`    INT          NOT NULL DEFAULT 0,
  `fav_count`     INT          NOT NULL DEFAULT 0,
  `comment_count` INT          NOT NULL DEFAULT 0,
  `view_count`    INT          NOT NULL DEFAULT 0,
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_note_user` (`user_id`, `created_at`),
  KEY `idx_note_status_time` (`status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='探店笔记表';

CREATE TABLE IF NOT EXISTS `note_image` (
  `id`      BIGINT       NOT NULL COMMENT '主键ID',
  `note_id` BIGINT       NOT NULL COMMENT '笔记ID',
  `url`     VARCHAR(255) NOT NULL COMMENT '图片URL',
  `sort`    INT          NOT NULL DEFAULT 0 COMMENT '排序',
  PRIMARY KEY (`id`),
  KEY `idx_note_img` (`note_id`, `sort`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='笔记图片表';

CREATE TABLE IF NOT EXISTS `tag` (
  `id`        BIGINT      NOT NULL COMMENT '主键ID',
  `name`      VARCHAR(32) NOT NULL COMMENT '标签名',
  `use_count` INT         NOT NULL DEFAULT 0 COMMENT '使用次数',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tag_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='标签表';

CREATE TABLE IF NOT EXISTS `note_tag` (
  `note_id` BIGINT NOT NULL,
  `tag_id`  BIGINT NOT NULL,
  PRIMARY KEY (`note_id`, `tag_id`),
  KEY `idx_tag_note` (`tag_id`, `note_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='笔记标签关联表';

CREATE TABLE IF NOT EXISTS `note_like` (
  `id`         BIGINT   NOT NULL,
  `note_id`    BIGINT   NOT NULL,
  `user_id`    BIGINT   NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_note_like` (`note_id`, `user_id`),
  KEY `idx_user_like` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='笔记点赞表';

CREATE TABLE IF NOT EXISTS `note_favorite` (
  `id`         BIGINT   NOT NULL,
  `note_id`    BIGINT   NOT NULL,
  `user_id`    BIGINT   NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_note_fav` (`note_id`, `user_id`),
  KEY `idx_user_fav` (`user_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='笔记收藏表';

CREATE TABLE IF NOT EXISTS `comment` (
  `id`         BIGINT       NOT NULL,
  `note_id`    BIGINT       NOT NULL,
  `user_id`    BIGINT       NOT NULL,
  `content`    VARCHAR(500) NOT NULL,
  `status`     TINYINT      NOT NULL DEFAULT 1 COMMENT '1=正常 0=已删除',
  `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_comment_note` (`note_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='笔记评论表';

-- ============================================================
-- 3. 交易域：ai_trade
-- ============================================================
USE `ai_trade`;

CREATE TABLE IF NOT EXISTS `shop` (
  `id`          BIGINT       NOT NULL COMMENT '主键ID',
  `owner_id`    BIGINT       NOT NULL COMMENT '归属商家用户ID',
  `name`        VARCHAR(100) NOT NULL COMMENT '店铺名称',
  `category`    VARCHAR(32)  NOT NULL COMMENT '品类',
  `area`        VARCHAR(64)  NOT NULL COMMENT '商圈',
  `address`     VARCHAR(255) NOT NULL COMMENT '详细地址',
  `phone`       VARCHAR(20)  NOT NULL COMMENT '门店电话',
  `logo`        VARCHAR(255) NULL COMMENT 'Logo URL',
  `images`      TEXT         NULL COMMENT '门店图JSON数组',
  `description` VARCHAR(500) NULL COMMENT '简介',
  `open_time`   VARCHAR(64)  NULL COMMENT '营业时间',
  `status`      VARCHAR(20)  NOT NULL DEFAULT 'OPEN' COMMENT 'OPEN / CLOSED',
  `created_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_shop_owner` (`owner_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='门店表';

CREATE TABLE IF NOT EXISTS `product` (
  `id`             BIGINT         NOT NULL COMMENT '主键ID',
  `shop_id`        BIGINT         NOT NULL COMMENT '所属门店ID',
  `title`          VARCHAR(120)   NOT NULL COMMENT '套餐标题',
  `description`    TEXT           NULL COMMENT '套餐图文详情',
  `cover`          VARCHAR(255)   NULL COMMENT '封面图',
  `category`       VARCHAR(32)    NOT NULL COMMENT '品类',
  `type`           VARCHAR(20)    NOT NULL COMMENT 'PACKAGE / VOUCHER / CARD / EXPERIENCE',
  `original_price` DECIMAL(10, 2) NOT NULL COMMENT '原价',
  `price`          DECIMAL(10, 2) NOT NULL COMMENT '团购价',
  `stock`          INT            NOT NULL DEFAULT 0 COMMENT '可售库存',
  `per_user_limit` INT            NOT NULL DEFAULT 5 COMMENT '每人累计有效限购数',
  `rules`          TEXT           NULL COMMENT '使用规则',
  `use_time_desc`  VARCHAR(255)   NULL COMMENT '可用时段与有效期说明',
  `status`         VARCHAR(10)    NOT NULL DEFAULT 'ON' COMMENT 'ON / OFF',
  `sold_count`     INT            NOT NULL DEFAULT 0 COMMENT '累计销量',
  `created_at`     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_product_shop` (`shop_id`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='团购套餐表';

CREATE TABLE IF NOT EXISTS `seckill_campaign` (
  `id`           BIGINT       NOT NULL COMMENT '主键ID',
  `title`        VARCHAR(100) NOT NULL COMMENT '活动名称',
  `description`  VARCHAR(500) NULL COMMENT '活动说明',
  `signup_start` DATETIME     NOT NULL COMMENT '报名开始时间',
  `signup_end`   DATETIME     NOT NULL COMMENT '报名截止时间',
  `status`       VARCHAR(20)  NOT NULL DEFAULT 'DRAFT' COMMENT 'DRAFT / SIGNUP / SIGNUP_ENDED / ENDED',
  `created_by`   BIGINT       NOT NULL COMMENT '发布管理员ID',
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='秒杀活动表';

CREATE TABLE IF NOT EXISTS `seckill_application` (
  `id`            BIGINT         NOT NULL COMMENT '场次明细ID（applicationId）',
  `campaign_id`   BIGINT         NOT NULL COMMENT '秒杀活动ID',
  `shop_id`       BIGINT         NOT NULL COMMENT '报名门店ID',
  `product_id`    BIGINT         NOT NULL COMMENT '报名套餐ID',
  `seckill_price` DECIMAL(10, 2) NOT NULL COMMENT '秒杀价',
  `seckill_stock` INT            NOT NULL COMMENT '划拨秒杀库存（审核排期时从 product.stock 冻结）',
  `remark`        VARCHAR(255)   NULL COMMENT '商家报名备注',
  `status`        VARCHAR(20)    NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / REJECTED / SCHEDULED / LIVE / ENDED',
  `start_time`    DATETIME       NULL COMMENT '开抢时间',
  `end_time`      DATETIME       NULL COMMENT '结束时间',
  `reject_reason` VARCHAR(255)   NULL COMMENT '驳回原因',
  `reviewer_id`   BIGINT         NULL COMMENT '审核管理员ID',
  `reviewed_at`   DATETIME       NULL COMMENT '审核时间',
  `created_at`    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_campaign_shop` (`campaign_id`, `shop_id`),
  KEY `idx_seckill_status_time` (`status`, `start_time`, `end_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='秒杀报名与场次表';

CREATE TABLE IF NOT EXISTS `orders` (
  `id`             BIGINT         NOT NULL COMMENT '主键ID',
  `order_no`       VARCHAR(32)    NOT NULL COMMENT '订单号（唯一）',
  `user_id`        BIGINT         NOT NULL COMMENT '下单用户ID',
  `shop_id`        BIGINT         NOT NULL COMMENT '门店ID',
  `product_id`     BIGINT         NOT NULL COMMENT '套餐ID',
  `order_type`     VARCHAR(20)    NOT NULL COMMENT 'NORMAL / SECKILL',
  `application_id` BIGINT         NULL COMMENT '秒杀场次ID（普通单为NULL）',
  `quantity`       INT            NOT NULL DEFAULT 1 COMMENT '购买数量',
  `unit_price`     DECIMAL(10, 2) NOT NULL COMMENT '成交单价',
  `total_amount`   DECIMAL(10, 2) NOT NULL COMMENT '订单总金额',
  `status`         VARCHAR(24)    NOT NULL DEFAULT 'PENDING_PAYMENT' COMMENT 'PENDING_PAYMENT / PAID / VERIFIED / CLOSED / REFUNDED',
  `pay_time`       DATETIME       NULL COMMENT '支付时间',
  `close_time`     DATETIME       NULL COMMENT '关闭时间',
  `verify_code`    VARCHAR(16)    NULL COMMENT '8位核销码（唯一）',
  `verify_time`    DATETIME       NULL COMMENT '核销时间',
  `verify_by`      BIGINT         NULL COMMENT '核销操作人ID',
  `created_at`     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  UNIQUE KEY `uk_user_app_id` (`user_id`, `application_id`),
  UNIQUE KEY `uk_verify_code` (`verify_code`),
  KEY `idx_order_user` (`user_id`, `created_at`),
  KEY `idx_order_shop` (`shop_id`, `created_at`),
  KEY `idx_order_status_ctime` (`status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='订单表';

CREATE TABLE IF NOT EXISTS `payment_record` (
  `id`            BIGINT         NOT NULL,
  `payment_no`    VARCHAR(32)    NOT NULL COMMENT '支付流水号',
  `order_no`      VARCHAR(32)    NOT NULL COMMENT '关联订单号',
  `amount`        DECIMAL(10, 2) NOT NULL,
  `channel`       VARCHAR(20)    NOT NULL DEFAULT 'MOCK',
  `status`        VARCHAR(20)    NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / SUCCESS',
  `callback_time` DATETIME       NULL,
  `sign`          VARCHAR(128)   NULL COMMENT 'HMAC-SHA256 回调签名',
  `created_at`    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_payment_no` (`payment_no`),
  KEY `idx_pay_order` (`order_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='支付流水表';

CREATE TABLE IF NOT EXISTS `refund_record` (
  `id`         BIGINT         NOT NULL,
  `refund_no`  VARCHAR(32)    NOT NULL COMMENT '退款单号',
  `order_no`   VARCHAR(32)    NOT NULL COMMENT '关联订单号',
  `user_id`    BIGINT         NOT NULL,
  `amount`     DECIMAL(10, 2) NOT NULL,
  `reason`     VARCHAR(255)   NULL,
  `status`     VARCHAR(20)    NOT NULL DEFAULT 'SUCCESS',
  `created_at` DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_refund_no` (`refund_no`),
  UNIQUE KEY `uk_refund_order` (`order_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='退款记录表';
