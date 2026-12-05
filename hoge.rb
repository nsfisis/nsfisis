H = 100
W = 100
C0 = [0] * 3
C1 = [255] * 3

I = Array.new(H) { Array.new(W) { C1.dup } }

S = [W, H].min / 100.0
OX = (W - 100 * S) / 2
OY = (H - 100 * S) / 2

def p(y, x, c, a = 1.0)
  y, x = y.to_i, x.to_i
  return if x < 0 || x >= W || y < 0 || y >= H || a <= 0
  I[y][x] = a >= 1.0 ? c : (0..2).map { (c[it] * a + I[y][x][it] * (1 - a)).round }
end

def c(cx, cy, r, c)
  cx, cy, r = OX + cx * S, OY + cy * S, r * S
  ((cy - r).floor...(cy + r).ceil).each do |y|
    ((cx - r).floor...(cx + r).ceil).each do |x|
      p(y, x, c) if (x-cx)**2 + (y-cy)**2 <= r**2
    end
  end
end

def l(y0, x0, y1, x1, c, w)
  y0, x0, y1, x1, w = OY + y0 * S, OX + x0 * S, OY + y1 * S, OX + x1 * S, w * S
  k = w.ceil
  dy = y1 - y0
  dx = x1 - x0
  l = Math.hypot(dx, dy)
  return if l == 0
  s = (l * 2).to_i
  (0..s).each do |i|
    t = i.to_f / s
    cy = y0 + dy * t
    cx = x0 + dx * t
    (-k..k).each do |oy|
      (-k..k).each do |ox|
        p(cy + oy, cx + ox, c) if ox**2 + oy**2 <= w**2
      end
    end
  end
end

def r(x, y, w, h, c, a = 1)
  x0, x1 = (OX + x * S).round, (OX + (x + w) * S).round
  y0, y1 = (OY + y * S).round, (OY + (y + h) * S).round
  (y0...y1).each do |py|
    (x0...x1).each do |px|
      p(py, px, c, a)
    end
  end
end

srand(42)

c(50, 50, 50, [255, 165, 0])
c(50, 50, 47, C1)
c(50, 50, 44, [255, 165, 0])

10.times do |t|
  u = t * Math::PI / 5
  lx = 50 + 45 * Math.sin(u)
  ly = 50 - 45 * Math.cos(u)
  l(ly, lx, 50, 50, C1, 1)
end

B = I.map(&:dup)

def frame(f)
  I.replace(B.map(&:dup))
  10.times do |dy|
    10.times do |dx|
      x = dx * 10
      y = dy * 10
      next if x < 50
      next if (x - 45)**2 + (y - 45)**2 > 55**2
      next if rand < 0.167 * f
      c = [[255, 165, 0], [255, 140, 0], [255, 215, 0], [255, 205, 114],
           [255, 210, 127], [255, 192, 76], [255, 169, 12], [255, 228, 178]].sample
      r(x, y, 10, 10, c, 0.9 - f * 0.05)
    end
  end
  r(30, 35, 6, 25, C0)
  r(64, 35, 6, 25, C0)
end

def kitty?
  require "io/console"
  IO.console&.raw do |t|
    t.write "\e_Gi=31,s=1,v=1,a=q,t=d,f=24;AAAA\e\\\e[c"
    r = +""
    until r =~ /\e\[\?[\d;]*c/
      return false unless t.wait_readable(1)
      r << t.readpartial(256)
    end
    r.include?("\e_Gi=31;OK\e\\")
  end
end

def g(k, d)
  n = d.bytesize.fdiv(4096).ceil
  n.times do |i|
    print "\e_G#{i == 0 ? k : k[/a=f,/]}q=2,m=#{i < n - 1 ? 1 : 0};#{d[i * 4096, 4096]}\e\\"
  end
end

if $stdout.tty? && kitty?
  id = Random.new.rand(1..0xffffffff)
  4.times do |n|
    4.times do |f|
      frame(f)
      d = [I.flatten.pack("C*")].pack("m0")
      z = f == 3 ? 800 : 67
      if n == 0 && f == 0
        g("a=T,i=#{id},f=24,s=#{W},v=#{H},", d)
        print "\e_Ga=a,i=#{id},r=1,z=#{z},q=2\e\\"
      else
        g("a=f,i=#{id},f=24,s=#{W},v=#{H},z=#{z},", d)
      end
    end
  end
  print "\e_Ga=a,i=#{id},s=3,v=1,q=2\e\\"
  puts
else
  frame(3)
  puts "P3"
  puts "#{W} #{H}"
  puts "255"
  I.each do |l|
    puts l.map { it * " " } * " "
  end
end
