local stockkey=KEYS[1]
local userskey=KEYS[2]
local userid=ARGV[1]

local removed = redis.call('SREM', userskey, userid)
if (removed==1) then
redis.call('INCR', stockkey)
return 1
end
return 0