package com.locallife.m0.controller;

import com.locallife.common.result.Result;
import com.locallife.m0.dto.SeckillOrderMessage;
import org.apache.rocketmq.spring.core.RocketMQTemplate;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.script.DefaultRedisScript;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.messaging.support.MessageBuilder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/demo/seckill")
public class SeckillDemoController {

    private final StringRedisTemplate stringRedisTemplate;
    private final RocketMQTemplate rocketMQTemplate;
    private static final DefaultRedisScript<Long> SECKILL_SCRIPT;
    private static final Logger log = LoggerFactory.getLogger(SeckillDemoController.class);


    static {
        SECKILL_SCRIPT = new DefaultRedisScript<>();
        SECKILL_SCRIPT.setLocation(new org.springframework.core.io.ClassPathResource("lua/seckill.lua"));
        SECKILL_SCRIPT.setResultType(Long.class);
    }
    private static final DefaultRedisScript<Long> ROLLBACK_SCRIPT;
    static {
        ROLLBACK_SCRIPT = new DefaultRedisScript<>();
        ROLLBACK_SCRIPT.setLocation(new org.springframework.core.io.ClassPathResource("lua/seckill_rollback.lua"));
        ROLLBACK_SCRIPT.setResultType(Long.class);
    }




    public SeckillDemoController(StringRedisTemplate stringRedisTemplate, RocketMQTemplate rocketMQTemplate) {
        this.stringRedisTemplate = stringRedisTemplate;
        this.rocketMQTemplate = rocketMQTemplate;
    }


    @PostMapping("/preheat/{appId}")
    //（活动持续秒数，不传默认 3600）
    public Result<String> preheat(@PathVariable Long appId, @RequestParam(defaultValue = "10") Integer stock, @RequestParam(defaultValue = "3600") Long durationSeconds) {
        long nowMs = System.currentTimeMillis();
        long endMs = nowMs + durationSeconds * 1000;   // 活动结束时间戳
        String itemKey = "seckill:item:" + appId;
        String stockKey = "seckill:stock:" + appId;
        String usersKey = "seckill:users:" + appId;
        stringRedisTemplate.opsForHash().putAll(itemKey, Map.of(
                "status", "LIVE",
                "startTime", String.valueOf(nowMs),
                "endTime", String.valueOf(endMs)

        ));
        stringRedisTemplate.opsForValue().set(stockKey, String.valueOf(stock));
        stringRedisTemplate.delete(usersKey);
        return Result.ok("预热成功");
    }

    @PostMapping("/grab/{appId}")
    public Result<String> grab(@PathVariable Long appId, @RequestParam Long userId) {
        String itemKey = "seckill:item:" + appId;
        String stockKey = "seckill:stock:" + appId;
        String usersKey = "seckill:users:" + appId;
        Long code = stringRedisTemplate.execute(SECKILL_SCRIPT, List.of(itemKey, stockKey, usersKey), String.valueOf(userId), String.valueOf(System.currentTimeMillis()));
        if (code == null) {
            return Result.fail(500, "系统异常");
        }
        switch (code.intValue()) {

            case 0:
                String orderNo="SK" + System.currentTimeMillis() + "_" + userId;
                try {
                    SeckillOrderMessage message = new SeckillOrderMessage(orderNo, userId, appId);
                    rocketMQTemplate.syncSend("seckill-order", message);
                    try {
                        rocketMQTemplate.syncSend("seckill-order-timeout", MessageBuilder.withPayload(message).build(),3000,3);
                    }
                    catch (Exception e) {
                        log.warn("发送秒杀MQ超时，orderNo={}", orderNo, e);
                    }
                    return Result.ok("抢购成功，订单号：" + orderNo);


                }
                catch (Exception e){
                    stringRedisTemplate.execute(ROLLBACK_SCRIPT, List.of(stockKey, usersKey), String.valueOf(userId));
                    log.error("发送秒杀MQ失败，已回滚Redis，orderNo={}", orderNo, e);
                    return Result.fail(500, "系统繁忙，请重试");

                }



            case 1:
                return Result.fail(1001, "场次不存在或未上线");


            case 2:
                return Result.fail(1002, "活动未开始");


            case 3:
                return Result.fail(1003, "活动已结束");


            case 4:
                return Result.fail(1004, "已售罄");


            case 5:
                return Result.fail(1005, "您已抢购过");


            default:
                return Result.fail(500, "未知错误");
        }



    }

}

