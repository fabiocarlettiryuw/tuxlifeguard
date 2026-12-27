#!/usr/bin/env python3
"""Disegna logo, sfondo, schermata di avvio e tema Plymouth di TuxLifeguard (serve rsvg-convert)."""
import math, subprocess, pathlib
R = pathlib.Path(__file__).resolve().parent.parent
C = R / "config/includes.chroot"
NOTTE, MARE, ROSSO, CORDA, ACCIAIO, LUCE = "#071a2b", "#0d3350", "#e4432f", "#f6ead2", "#9fb6c6", "#ffc845"

def p(a, r): return r * math.cos(math.radians(a)), r * math.sin(math.radians(a))

def anello(a0, a1, r0, r1):
    x0, y0 = p(a0, r1); x1, y1 = p(a1, r1); x2, y2 = p(a1, r0); x3, y3 = p(a0, r0)
    return f"M{x0:.2f} {y0:.2f}A{r1} {r1} 0 0 1 {x1:.2f} {y1:.2f}L{x2:.2f} {y2:.2f}A{r0} {r0} 0 0 0 {x3:.2f} {y3:.2f}Z"

def logo():
    """Un salvagente che tiene a galla un disco rigido. Raggio 100, centrato in 0,0."""
    s = [f'<circle r="100" fill="{CORDA}"/>']
    s += [f'<path d="{anello(a-24, a+24, 62, 100)}" fill="{ROSSO}"/>' for a in (45, 135, 225, 315)]
    # ombra interna e bordo del salvagente
    s.append(f'<circle r="99" fill="none" stroke="{NOTTE}" stroke-opacity=".22" stroke-width="2"/>')
    s.append(f'<path d="M-73 -37A82 82 0 0 1 37 -73" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="5" stroke-linecap="round"/>')
    s.append(f'<circle r="63" fill="{NOTTE}"/>')
    # disco
    s.append(f'<circle r="51" fill="{ACCIAIO}"/><circle r="51" fill="url(#riflesso)"/>')
    s += [f'<circle r="{r}" fill="none" stroke="{NOTTE}" stroke-opacity=".2" stroke-width="1.2"/>' for r in (24, 33, 42)]
    s.append(f'<circle r="14" fill="{NOTTE}"/><circle r="5.5" fill="{LUCE}"/>')
    # braccio della testina
    s.append(f'<path d="M47 45L12 25" stroke="{NOTTE}" stroke-width="11" stroke-linecap="round"/>'
             f'<path d="M47 45L12 25" stroke="{LUCE}" stroke-width="6" stroke-linecap="round"/>'
             f'<circle cx="46" cy="44" r="9" fill="{LUCE}" stroke="{NOTTE}" stroke-width="3"/>')
    return "".join(s)

DEFS = ('<linearGradient id="riflesso" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".7"/>'
        '<stop offset=".45" stop-color="#fff" stop-opacity="0"/><stop offset=".6" stop-color="#fff" stop-opacity=".45"/>'
        '<stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>')

def onda(w, h, y, amp, lung, fase, colore, op=1.0):
    pt = [f"{x},{y + amp*math.sin(2*math.pi*x/lung+fase) + amp*.4*math.sin(2*math.pi*x/(lung*.43)+fase*2):.1f}" for x in range(0, w+13, 12)]
    return f'<polygon points="0,{h} {" ".join(pt)} {w},{h}" fill="{colore}" fill-opacity="{op}"/>'

def scena(w, h, cx, cy, scala, orizzonte, titolo=None):
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs>{DEFS}'
         f'<linearGradient id="cielo" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#04101c"/><stop offset=".75" stop-color="#0c2d47"/><stop offset="1" stop-color="#16496b"/></linearGradient>'
         f'</defs>'
         f'<rect width="{w}" height="{h}" fill="url(#cielo)"/>']
    # stelle: posizioni fisse, niente casualita'
    for i in range(70):
        x = (i * 613 + 97) % w; y = (i * 271 + 41) % int(orizzonte * .85)
        s.append(f'<circle cx="{x}" cy="{y}" r="{.8 + (i % 4) * .4:.1f}" fill="#dfeaf2" fill-opacity="{.18 + (i % 5) * .09:.2f}"/>')
    s.append(onda(w, h, orizzonte - 30, 9, w*.31, .4, "#12405f"))
    s.append(onda(w, h, orizzonte + 10, 13, w*.37, 1.7, "#0f3854"))
    s.append(f'<g transform="translate({cx} {cy}) rotate(-9) scale({scala})">{logo()}</g>')
    d = scala * 100
    s.append(onda(w, h, cy + d*.66, d*.05, w*.29, .9, "#0b2c45", .93))
    s.append(onda(w, h, cy + d*.95, d*.06, w*.35, 2.6, "#092338"))
    s.append(onda(w, h, cy + d*1.3, d*.06, w*.42, 4.1, NOTTE))
    if titolo:
        tx, ty, dim, sotto = titolo
        s.append(f'<text x="{tx}" y="{ty}" font-family="Montserrat" font-weight="800" font-size="{dim}" fill="#fff">Tux<tspan fill="{LUCE}">Lifeguard</tspan></text>')
        if sotto:
            s.append(f'<text x="{tx+3}" y="{ty+dim*.62}" font-family="Montserrat" font-weight="500" font-size="{dim*.29:.0f}" fill="{ACCIAIO}">{sotto}</text>')
    return "".join(s) + "</svg>"

def png(svg, dest, w=None):
    dest.parent.mkdir(parents=True, exist_ok=True)
    tmp = dest.with_suffix(".tmp.svg"); tmp.write_text(svg)
    subprocess.run(["rsvg-convert", *(["-w", str(w)] if w else []), "-o", str(dest), str(tmp)], check=True); tmp.unlink()

def ascii_logo():
    """Lo stesso salvagente, calcolato: # rosso, : chiaro, = disco."""
    righe = []
    for j in range(13):
        r = ""; y = (j - 6) / 6.0
        for i in range(27):
            x = (i - 13) / 13.0; d = math.hypot(x, y); a = math.degrees(math.atan2(y, x)) % 90
            if d > 1.03: r += " "
            elif d > .64: r += "#" if 21 < a < 69 else ":"
            elif d > .49: r += " "
            elif d > .17: r += "="
            else: r += "o"
        righe.append(r)
    return righe

if __name__ == "__main__":
    solo = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-104 -104 208 208" width="512" height="512"><defs>{DEFS}</defs>{logo()}</svg>'
    d = C / "usr/share/tuxlifeguard"; d.mkdir(parents=True, exist_ok=True)
    (d / "logo.svg").write_text(solo)
    png(scena(1920, 1080, 1370, 600, 2.75, 610, (150, 470, 104, "Boot. Recupera. Ripara.")), C / "usr/share/backgrounds/tuxlifeguard.png")
    png(scena(1920, 1080, 1490, 560, 2.5, 640, (170, 235, 92, None)), R / "config/includes.binary/boot/grub/tlg/sfondo.png")
    png(scena(640, 480, 500, 150, .9, 250, (40, 90, 44, None)), R / "config/includes.binary/isolinux/splash.png")
    t = C / "usr/share/plymouth/themes/tuxlifeguard"
    png(solo, t / "logo.png", 240)
    png(f'<svg xmlns="http://www.w3.org/2000/svg" width="420" height="70"><text x="210" y="50" text-anchor="middle" font-family="Montserrat" font-weight="800" font-size="46" fill="#fff">Tux<tspan fill="{LUCE}">Lifeguard</tspan></text></svg>', t / "nome.png")
    png(f'<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><circle cx="5" cy="5" r="5" fill="{LUCE}"/></svg>', t / "punto.png")
    print("\n".join(ascii_logo()))
