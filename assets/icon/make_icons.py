import cairocffi as cairo, sys
out = sys.argv[1]
INDIGO=(0x1E/255,0x2A/255,0x5A/255); OCHRE=(0xE0/255,0xA6/255,0x3A/255)
COTTON=(0xF5/255,0xF2/255,0xEC/255); NIGHT=(0x14/255,0x16/255,0x1E/255); WHITE=(1,1,1)

def mark(ctx, size, frac, ink, you, ring):
    """The Ìrókò roots mark (same geometry as the splash: 120-unit box), filling `frac` of the canvas."""
    s = size*frac/94.0           # mark spans y 13..107 (94 units)
    ox = size/2 - 60*s; oy = size/2 - 60*s
    P = lambda x,y: (ox+x*s, oy+y*s)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.set_line_width(6*s); ctx.set_source_rgb(*ink)
    for a,b in [((60,96),(60,26)),((60,78),(38,100)),((60,78),(82,100)),((60,46),(34,28)),((60,46),(86,28))]:
        ctx.move_to(*P(*a)); ctx.line_to(*P(*b)); ctx.stroke()
    for n in [(38,100),(82,100),(34,28),(86,28),(60,20)]:
        ctx.arc(*P(*n), 7*s, 0, 6.2832); ctx.fill()
    if ring is not None:
        ctx.set_source_rgb(*ring); ctx.arc(*P(60,62), 13*s, 0, 6.2832); ctx.fill()
    else:  # monochrome: cut a gap around the "you" node instead of painting it
        ctx.set_operator(cairo.OPERATOR_CLEAR); ctx.arc(*P(60,62), 13*s, 0, 6.2832); ctx.fill()
        ctx.set_operator(cairo.OPERATOR_OVER)
    ctx.set_source_rgb(*you); ctx.arc(*P(60,62), 10*s, 0, 6.2832); ctx.fill()

def png(name, size, bg=None, frac=0.6, ink=COTTON, you=OCHRE, ring=INDIGO, radius=0):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, size, size); ctx = cairo.Context(surf)
    if bg:
        ctx.set_source_rgb(*bg)
        if radius:
            r=size*radius; ctx.new_sub_path()
            for cx,cy,a in [(size-r,r,-1.5708),(size-r,size-r,0),(r,size-r,1.5708),(r,r,3.1416)]:
                ctx.arc(cx,cy,r,a,a+1.5708)
            ctx.close_path(); ctx.fill()
        else: ctx.paint()
    mark(ctx, size, frac, ink, you, ring)
    surf.write_to_png(f"{out}/{name}")

png("icon.png", 1024, bg=INDIGO, frac=0.62)                                 # iOS / web / fallback: full bleed
png("icon_foreground.png", 1024, frac=0.50)                                 # Android adaptive: inside the safe zone
png("icon_monochrome.png", 1024, frac=0.50, ink=WHITE, you=WHITE, ring=None) # Android 13 themed icons
png("splash.png", 768, frac=0.40, ink=INDIGO, ring=COTTON)                  # native splash, light
png("splash_dark.png", 768, frac=0.40, ink=COTTON, ring=NIGHT)              # native splash, dark
png("preview_rounded.png", 512, bg=INDIGO, frac=0.62, radius=0.22)          # just for looking at
