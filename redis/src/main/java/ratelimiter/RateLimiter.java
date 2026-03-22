package ratelimiter;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.time.Instant;

import redis.clients.jedis.Jedis;
import redis.clients.jedis.JedisPool;

public class RateLimiter {

  private final Jedis redis;
  private final String label;
  private final long maxRequestCount;
  private final long timeWindowSeconds;

  public RateLimiter(Jedis redis, String label, long maxRequestCount, long timeWindowSeconds) {
    this.redis = redis;
    this.label = label;
    this.maxRequestCount = maxRequestCount;
    this.timeWindowSeconds = timeWindowSeconds;
  }

  public boolean pass() {
    long now = System.currentTimeMillis();
    long windowStart = now - timeWindowSeconds * 1000;

    String script =
        "local key = KEYS[1] " +
            "local now = tonumber(ARGV[1]) " +
            "local windowStart = tonumber(ARGV[2]) " +
            "local max = tonumber(ARGV[3]) " +
            "local ttl = tonumber(ARGV[4]) " +
            "local label_id = ARGV[5] " +
            "redis.call('ZREMRANGEBYSCORE', key, 0, windowStart) " +
            "local count = redis.call('ZCARD', key) " +
            "if count >= max then " +
            "  return 0 " +
            "end " +
            "redis.call('ZADD', key, now, label_id) " +
            // добвила TTL
            "redis.call('EXPIRE', key, ttl) " +
            "return 1";

    //сделала идентификатор запроса уникальным, чтобы предотвратить перезапись
    String label_id = now + "-" + java.util.UUID.randomUUID();

    Object result = redis.eval(
        script,
        1,
        label,
        String.valueOf(now),
        String.valueOf(windowStart),
        String.valueOf(maxRequestCount),
        String.valueOf(timeWindowSeconds + 1),
        label_id
    );

    return Long.valueOf(1).equals(result);
  }

  public static void main(String[] args) {
    JedisPool pool = new JedisPool("localhost", 6379);

    try (Jedis redis = pool.getResource()) {
      RateLimiter rateLimiter = new RateLimiter(redis, "pr_rate", 1, 1);

      BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
      long prev = Instant.now().toEpochMilli();
      long now;

      while (true) {
        try {
          String s = br.readLine();
          if (s == null || s.equals("q")) {
            return;
          }
          boolean passed = rateLimiter.pass();

          now = Instant.now().toEpochMilli();
          if (passed) {
            System.out.printf("%d ms: %s", now - prev, "passed");
            prev = now;
          } else {
            System.out.printf("%d ms: %s", now - prev, "limited");
          }
        } catch (IOException e) {
          e.printStackTrace();
        }
      }

    }
  }
}
