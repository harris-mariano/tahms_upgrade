if defined?(Bullet) && ENV["ENABLE_BULLET"] == "true"
  Bullet.enable = true
  Bullet.alert = true
end