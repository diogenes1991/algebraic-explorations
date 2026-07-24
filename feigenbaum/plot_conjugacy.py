"""
feigenbaum/plot_conjugacy.py

Generates three figure files from logistic-map orbit data:

  fig_logistic.png    — standard (x vs r) bifurcation diagram
  fig_conjugated.png  — straightened (z vs t) after Mandelbrot conjugacy
  fig_combined.png    — both panels side by side

Conjugacy (derived in tex/main.tex):
  t = r - 1
  z = r(1/2 - x)           so that  z_{n+1} = z_n^2 + c
  c = r/2 - r^2/4 = (1 - t^2) / 4

All orbit data come from iterating  f_r(x) = r·x·(1-x).
No Mandelbrot iteration is used.

The (t, z) diagram is symmetric about t = 0 because r = 1 + t  and  r = 1 - t
give c = (1 - t^2)/4 in both cases, hence identical z-orbits.
"""

import numpy as np
import matplotlib.pyplot as plt
import matplotlib.ticker as ticker


# ---------------------------------------------------------------------------
# Orbit generation
# ---------------------------------------------------------------------------

def logistic_orbit(r_values, n_warmup=1200, n_collect=300,
                   x0=0.5, bound=50.0):
    """
    Iterate f_r(x) = r*x*(1-x) for each r, discard n_warmup transients,
    collect n_collect orbit points.  Silently drops divergent r-values.
    """
    rs, xs = [], []
    for r in r_values:
        x = float(x0)
        ok = True
        for _ in range(n_warmup):
            x = r * x * (1.0 - x)
            if not (-bound < x < bound):
                ok = False
                break
        if not ok:
            continue
        for _ in range(n_collect):
            x = r * x * (1.0 - x)
            if not (-bound < x < bound):
                break
            rs.append(r)
            xs.append(x)
    return np.asarray(rs), np.asarray(xs)


# ---------------------------------------------------------------------------
# Panel-drawing helpers
# ---------------------------------------------------------------------------

DOT = dict(s=0.01, c='#111111', alpha=0.22, linewidths=0, rasterized=True)


def _vlines(ax, coords, color, lw=0.6, ls=':'):
    for v in coords:
        ax.axvline(v, color=color, lw=lw, ls=ls, zorder=3)


def _label_top(ax, pairs):
    """Label vertical lines: pairs = [(x_data, text, ha), ...]"""
    T = ax.get_xaxis_transform()
    for xv, txt, ha in pairs:
        ax.text(xv, 0.97, txt, transform=T, fontsize=7,
                ha=ha, va='top', color='#555')


def draw_logistic(ax, rs, xs):
    """Original (r, x) bifurcation diagram."""
    ax.scatter(rs, xs, **DOT)
    ax.axvline(1.0, color='#888', lw=0.9, ls='--', zorder=3)
    _vlines(ax, [-1.0,  3.0], '#b44')   # first period-doubling
    _vlines(ax, [-2.0,  4.0], '#448')   # chaos endpoints
    ax.set_xlabel(r'$r$', fontsize=13)
    ax.set_ylabel(r'$x$', fontsize=13)
    ax.set_xlim(-2.15, 4.15)
    _label_top(ax, [
        (-1.0, r'$r=-1$', 'right'),
        ( 3.0, r'$r=3$',  'left'),
        (-2.0, r'$r=-2$', 'right'),
        ( 4.0, r'$r=4$',  'left'),
        ( 1.0, r'$r=1$',  'left'),
    ])


def draw_conjugated(ax, ts, zs):
    """Straightened (t, z) diagram after the Mandelbrot conjugacy."""
    ax.scatter(ts, zs, **DOT)
    ax.axvline(0.0, color='#888', lw=0.9, ls='--', zorder=3)
    _vlines(ax, [-2.0,  2.0], '#b44')   # first period-doubling
    _vlines(ax, [-3.0,  3.0], '#448')   # chaos endpoints
    ax.set_xlabel(r'$t = r - 1$', fontsize=13)
    ax.set_ylabel(r'$z = r\left(\frac{1}{2} - x\right)$', fontsize=13)
    ax.set_xlim(-3.15, 3.15)
    _label_top(ax, [
        (-2.0, r'$t=-2$', 'right'),
        ( 2.0, r'$t=2$',  'left'),
        (-3.0, r'$t=-3$', 'right'),
        ( 3.0, r'$t=3$',  'left'),
        ( 0.0, r'$t=0$',  'left'),
    ])


# ---------------------------------------------------------------------------
# Generate data
# ---------------------------------------------------------------------------

r_vals = np.linspace(-2.0, 4.0, 4000)
print(f"Iterating logistic map for {len(r_vals)} r-values …")
rs, xs = logistic_orbit(r_vals)
print(f"Collected {len(rs):,} orbit points.")

ts = rs - 1.0
zs = rs * (0.5 - xs)


# ---------------------------------------------------------------------------
# Figure 1 — original logistic diagram
# ---------------------------------------------------------------------------

fig1, ax1 = plt.subplots(figsize=(7, 5.5))
fig1.subplots_adjust(left=0.12, right=0.97, top=0.95, bottom=0.12)
draw_logistic(ax1, rs, xs)
fig1.savefig('fig_logistic.png', dpi=200, bbox_inches='tight')
print("Saved → fig_logistic.png")
plt.close(fig1)


# ---------------------------------------------------------------------------
# Figure 2 — straightened (t, z) diagram
# ---------------------------------------------------------------------------

fig2, ax2 = plt.subplots(figsize=(7, 5.5))
fig2.subplots_adjust(left=0.14, right=0.97, top=0.95, bottom=0.12)
draw_conjugated(ax2, ts, zs)
fig2.savefig('fig_conjugated.png', dpi=200, bbox_inches='tight')
print("Saved → fig_conjugated.png")
plt.close(fig2)


# ---------------------------------------------------------------------------
# Figure 3 — combined side-by-side
# ---------------------------------------------------------------------------

fig3, (axL, axR) = plt.subplots(1, 2, figsize=(13, 5))
fig3.subplots_adjust(left=0.08, right=0.97, top=0.92, bottom=0.13, wspace=0.35)
draw_logistic(axL, rs, xs)
draw_conjugated(axR, ts, zs)
axL.set_title(r'Logistic map: $x$ vs $r$', fontsize=11, pad=5)
axR.set_title(
    r'Conjugated: $z$ vs $t$  $(c = \frac{1-t^2}{4})$',
    fontsize=11, pad=5)
fig3.savefig('fig_combined.png', dpi=200, bbox_inches='tight')
print("Saved → fig_combined.png")
plt.close(fig3)
