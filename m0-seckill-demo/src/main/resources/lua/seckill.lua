--[[0：抢购成功（执行 DECR 库存 + SADD 记录用户）


  1：场次不存在或未上线（status ~= 'LIVE'）


  2：活动未开始（nowMs < startTime）


  3：活动已结束（nowMs >= endTime）


  4：库存不足（库存 key 不存在或 <= 0）


  5：已抢购过（SISMEMBER == 1，一人一单）]]

local itemKey=KEYS[1] -- 包含字段 status、startTime、endTime
local stockKey=KEYS[2] -- 库存key
local usersKey=KEYS[3] -- 用户id集合key
local userId=ARGV[1] -- 用户id
local nowMs=ARGV[2] -- 当前时间毫秒


local info = redis.call('HMGET',itemKey,'status','startTime','endTime')
local status=info[1]
local startTime=info[2]
local endTime=info[3]

if status~='LIVE' or (not startTime) or (not endTime) then
return 1
end
if tonumber(startTime)>tonumber(nowMs) then
    return 2
end
if tonumber(endTime)<=tonumber(nowMs) then
    return 3
end
if redis.call('SISMEMBER',usersKey,userId)==1 then
    return 5
end
local stock=redis.call('GET',stockKey)
if (not stock) or tonumber(stock)<=0 then
    return 4
end
redis.call('DECR',stockKey)
redis.call('SADD',usersKey,userId)
return 0
