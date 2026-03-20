-- Doris建表语句（由MySQL建表语句转换）
-- 原始MySQL表：rpa_zhipin_score_details（打分分数明细）
--
-- 转换说明：
--   1. bigint(20) → BIGINT, int(11) → INT, tinyint → TINYINT
--   2. text → STRING（Doris 大文本类型）
--   3. timestamp → DATETIME（Doris 不支持 timestamp 类型）
--   4. 去除 AUTO_INCREMENT（Doris 不支持，主键由业务层或 sequence 生成）
--   5. 去除 ON UPDATE CURRENT_TIMESTAMP（Doris 不支持）
--   6. 采用 DUPLICATE KEY 明细模型（保留所有原始行，适合明细数据）
--   7. DISTRIBUTED BY HASH(id) 按主键散列分桶，BUCKETS 视实际数据量调整
--   8. 原 KEY 索引在 Doris 中通过 DUPLICATE KEY 前缀索引覆盖，高频过滤列靠前排列

CREATE TABLE `rpa_zhipin_score_details`
(
    `id`                      BIGINT       NOT NULL COMMENT '主键',
    `member_id`               BIGINT       NOT NULL DEFAULT '0' COMMENT '会员ID',
    `job_id`                  BIGINT       NOT NULL DEFAULT '0' COMMENT '职位ID',
    `rpa_zhipin_candidate_id` BIGINT       NOT NULL DEFAULT '0' COMMENT 'rpa_zhipin_candidate表的主键',
    `score_type`              INT          NOT NULL DEFAULT '0' COMMENT '分数类型，0-默认值（未知）;1-摘要打分；2-在线打分；3-初面打分',
    `calc_record_code`        VARCHAR(32)  NOT NULL DEFAULT '' COMMENT '打分编码',
    `is_match`                TINYINT      NOT NULL DEFAULT '0' COMMENT '是否匹配',
    `term_name`               VARCHAR(64)  NOT NULL DEFAULT '' COMMENT 'term名称；例如：姓名；性别',
    `term_key`                VARCHAR(128) NOT NULL DEFAULT '' COMMENT 'term 标识',
    `term_job_desc`           VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'term职位描述',
    `term_user_desc`          STRING       NULL COMMENT 'term用户描述',
    `valid`                   TINYINT      NOT NULL DEFAULT '1' COMMENT '是否有效。0-否；1-是；',
    `create_time`             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间'
)
DUPLICATE KEY(`id`, `member_id`, `job_id`, `rpa_zhipin_candidate_id`)
COMMENT '打分分数明细'
DISTRIBUTED BY HASH(`id`) BUCKETS 10
PROPERTIES (
    "replication_allocation" = "tag.location.default: 1"
);
