# frozen_string_literal: true

# Site favicon: a trefoil knot in the definition accent on the page colour. Writes
# ../favicon.svg (a 32 x 32 grid, so it stays crisp at 16 and 32 px). Plain Ruby.
#
# Rebuild all three favicon files (from the repository root):
#   bundle exec rake favicon
# which runs this script, then exports favicon-32.png and apple-touch-icon.png from the SVG
# with Inkscape (the Apple icon as an opaque square: iOS rounds the corners itself).
#
# The knot is the curve (sin t + 2 sin 2t, cos t - 2 cos 2t, -sin 3t), projected onto its first two
# coordinates. At each of the three crossings the strand with the larger third coordinate is drawn
# on top, over a gap in the page colour, so the picture is a true diagram of the trefoil. The
# drawing is scaled and moved so that its bounding box, stroke included, is centred on the tile.

PAGE = "#252a34"
ACCENT = "#b784ff"
GRID = 32.0
STROKE = 3.3     # the knot's line width
GAP = 6.6        # the width of the gap cut under each over-strand
MARGIN = 3.6     # the space between the knot (stroke included) and the tile's edge

def knot(t)
  [Math.sin(t) + 2 * Math.sin(2 * t), Math.cos(t) - 2 * Math.cos(2 * t), -Math.sin(3 * t)]
end

def num(x)
  format("%.2f", x).sub(/\.?0+\z/, "")
end

# Fine samples of the projected curve (y up), used to find the crossings and the bounding box.
N = 720
ts = (0..N).map { |i| 2 * Math::PI * i / N }
flat = ts.map { |t| knot(t)[0, 2] }

xs = flat.map(&:first)
ys = flat.map(&:last)
width = xs.max - xs.min
height = ys.max - ys.min
scale = (GRID - 2 * MARGIN - STROKE) / [width, height].max
cx = (xs.max + xs.min) / 2
cy = (ys.max + ys.min) / 2
to_grid = ->(x, y) { [GRID / 2 + scale * (x - cx), GRID / 2 - scale * (y - cy)] }

# Crossings: pairs of distant parameters whose projections (almost) coincide; keep one per crossing.
candidates = []
(0...N).each do |i|
  ((i + 20)...N).each do |j|
    next if [j - i, N - (j - i)].min < 20

    candidates << [ts[i], ts[j]] if Math.hypot(flat[i][0] - flat[j][0], flat[i][1] - flat[j][1]) < 0.016
  end
end
crossings = []
candidates.each do |a, b|
  pa = knot(a)
  next if crossings.any? { |c, _| Math.hypot(pa[0] - knot(c)[0], pa[1] - knot(c)[1]) < 0.5 }

  crossings << [a, b]
end
raise "expected 3 crossings, found #{crossings.size}" unless crossings.size == 3

path = lambda do |params, close: false|
  points = params.map { |t| to_grid.call(*knot(t)[0, 2]) }
  "M" + points.map { |x, y| "#{num(x)} #{num(y)}" }.join(" ") + (close ? "Z" : "")
end

body = +%(<path d="#{path.call(ts.each_slice(6).map(&:first), close: true)}" fill="none" stroke="#{ACCENT}" ) +
       %(stroke-width="#{num(STROKE)}" stroke-linejoin="round"/>)
crossings.each do |a, b|
  over = knot(a)[2] > knot(b)[2] ? a : b
  strand = path.call((-4..4).map { |k| over + 0.08 * k })
  body << %(<path d="#{strand}" fill="none" stroke="#{PAGE}" stroke-width="#{num(GAP)}"/>)
  body << %(<path d="#{strand}" fill="none" stroke="#{ACCENT}" stroke-width="#{num(STROKE)}" stroke-linecap="round"/>)
end

svg = %(<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">) +
      %(<rect width="32" height="32" rx="6" fill="#{PAGE}"/>#{body}</svg>\n)
out = File.expand_path("../favicon.svg", __dir__)
File.write(out, svg)
puts "Wrote assets/images/favicon.svg (#{svg.bytesize} bytes)"
