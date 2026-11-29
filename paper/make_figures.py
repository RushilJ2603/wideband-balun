"""Column-width figures for the paper, drawn from results/ and data/paper/.

    python3 make_figures.py
"""

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib import font_manager

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
RES = ROOT / "results"
GEO = ROOT / "geometry"
PAPER = ROOT / "data" / "paper"
OUT = HERE / "figures"

for f in ("times.ttf", "timesbd.ttf", "timesi.ttf"):
    p = Path("/mnt/c/Windows/Fonts") / f
    if p.exists():
        font_manager.fontManager.addfont(str(p))
plt.rcParams.update({
    "font.family": "serif",
    "font.serif": ["Times New Roman", "DejaVu Serif"],
    "mathtext.fontset": "stix",
    "font.size": 8,
    "axes.labelsize": 8,
    "legend.fontsize": 7,
    "xtick.labelsize": 7,
    "ytick.labelsize": 7,
    "axes.linewidth": 0.6,
    "grid.linewidth": 0.4,
    "grid.color": "0.85",
    "lines.linewidth": 1.1,
    "savefig.dpi": 300,
    "savefig.bbox": "tight",
    "savefig.pad_inches": 0.02,
})
W = 3.45
BLUE, ORANGE, GREEN, PURPLE, GREY = "#1f5fbf", "#d9571a", "#2e8b57", "#7b4fa8", "0.45"


def s_params(name):
    d = pd.read_csv(RES / f"{name}.csv")
    s11 = d.s11_re.to_numpy() + 1j * d.s11_im.to_numpy()
    s21 = d.s21_re.to_numpy() + 1j * d.s21_im.to_numpy() if "s21_re" in d else None
    return d.f_GHz.to_numpy(), s11, s21


def db(x):
    return 20 * np.log10(np.abs(x))


def s11_axes(ax, xlim=(0.5, 15), ylim=(-45, 0)):
    ax.axhline(-10, color="0.3", lw=0.6, ls=":")
    ax.set_xlim(*xlim)
    ax.set_ylim(*ylim)
    ax.grid(True)
    ax.set_ylabel(r"$|S_{11}|$ (dB)")


def save(fig, name):
    OUT.mkdir(exist_ok=True)
    fig.savefig(OUT / f"{name}.png")
    plt.close(fig)


def fig_layout():
    fig, axes = plt.subplots(2, 1, figsize=(W, 2.4), sharex=True)
    for ax, (name, label) in zip(axes, [("paper_B_stated", "(a) published profile, exponential over 45 mm"),
                                        ("improved", "(b) redesign, Klopfenstein over 60 mm")]):
        g = np.loadtxt(GEO / f"{name}.csv", delimiter=",", skiprows=1)
        z, w, wb = g[:, 0], g[:, 1], g[:, 2]
        ax.fill(np.r_[z, z[::-1]], np.r_[wb, -wb[::-1]] / 2, color="0.82", lw=0.5, ec="0.4", label="bottom conductor")
        ax.fill(np.r_[z, z[::-1]], np.r_[w, -w[::-1]] / 2, color=ORANGE, lw=0.5, ec="0.2", label="top strip")
        ax.set_ylim(-10, 10)
        ax.set_xlim(0, 70)
        ax.set_aspect("equal")
        ax.set_ylabel("y (mm)")
        ax.text(35, 10.8, label, ha="center", va="bottom", fontsize=7.5)
        ax.tick_params(length=2)
    axes[0].legend(loc="upper right", frameon=False, fontsize=6.5, bbox_to_anchor=(1.0, 0.98))
    axes[1].set_xlabel("z (mm), 50 Ω end at z = 0")
    fig.subplots_adjust(hspace=0.45)
    save(fig, "fig1_layout")


def fig_profile():
    a = pd.read_csv(RES / "profile_paper_B_stated.csv")
    b = pd.read_csv(RES / "profile_improved.csv")
    fig, ax = plt.subplots(figsize=(W, 1.75))
    ax.plot(a.z_mm, a.Z_ohm, color=ORANGE, label="published profile, exponential")
    ax.plot(b.z_mm, b.Z_ohm, color=BLUE, ls="--", label="redesign, Klopfenstein, $\\Gamma_m$ = 0.12")
    ax.set_xlim(0, 70)
    ax.set_ylim(40, 200)
    ax.grid(True)
    ax.set_xlabel("distance from the 50 Ω end (mm)")
    ax.set_ylabel("line impedance (Ω)")
    ax.legend(loc="lower right", frameon=False)
    save(fig, "fig2_profile")


def fig_structure_b():
    p = pd.read_csv(PAPER / "fig7d_structure_B.csv")
    f, s11, s21 = s_params("b2b_paper_B_stated")
    fig, ax = plt.subplots(figsize=(W, 1.9))
    ax.plot(p.f_GHz, p.paper_sim_s11_dB, color=GREY, ls="--", lw=0.9, label="[1], CST")
    ax.plot(p.f_GHz, p.paper_meas_s11_dB, color="0.65", lw=0.8, label="[1], measured")
    ax.plot(f, db(s11), color=BLUE, lw=1.2, label="this work, openEMS")
    s11_axes(ax, ylim=(-50, 0))
    ax.set_xlabel("frequency (GHz)")
    ax.legend(loc="lower right", frameon=True, framealpha=1, edgecolor="0.8")
    save(fig, "fig3_structure_b")


def fig_compare():
    fig, axes = plt.subplots(2, 1, figsize=(W, 2.95), sharex=True)
    for ax, (pre, label) in zip(axes, [("b2b", "(a) back to back"), ("single", "(b) one balun into 188 Ω")]):
        ax.axvspan(1, 2, color="0.92", lw=0)
        f, a, _ = s_params(f"{pre}_paper_B_stated")
        _, b, _ = s_params(f"{pre}_improved")
        ax.plot(f, db(a), color=ORANGE, label="published profile")
        ax.plot(f, db(b), color=BLUE, lw=1.2, label="redesign")
        s11_axes(ax)
        ax.set_title(label, fontsize=7.5, pad=2)
    axes[0].legend(loc="upper right", frameon=True, framealpha=1, edgecolor="0.8")
    axes[1].set_xlabel("frequency (GHz)")
    fig.subplots_adjust(hspace=0.22)
    save(fig, "fig4_compare")


def fig_steps():
    runs = [("single_paper_B_stated", "exponential, 45 mm (published)", ORANGE, "-"),
            ("single_step_exp60", "exponential, 60 mm", GREEN, "--"),
            ("single_step_klop45", "Klopfenstein, 45 mm", PURPLE, "-."),
            ("single_improved", "Klopfenstein, 60 mm (redesign)", BLUE, "-")]
    fig, ax = plt.subplots(figsize=(W, 1.9))
    for name, label, c, ls in runs:
        f, s11, _ = s_params(name)
        ax.plot(f, db(s11), color=c, ls=ls, label=label)
    s11_axes(ax, xlim=(0.6, 4), ylim=(-35, 0))
    ax.set_xlabel("frequency (GHz)")
    ax.legend(loc="upper right", frameon=True, framealpha=1, edgecolor="0.8", fontsize=6.5)
    save(fig, "fig5_steps")


def fig_spiral():
    p = pd.read_csv(PAPER / "fig10_spiral.csv")
    f, a, _ = s_params("spiral_full")
    g, b, _ = s_params("spiral_full_improved")
    fig, ax = plt.subplots(figsize=(W, 1.9))
    ax.plot(p.f_GHz, p.paper_sim_s11_dB, color=GREY, ls="--", lw=0.9, label="[1], CST")
    ax.plot(p.f_GHz, p.paper_meas_s11_dB, color="0.65", lw=0.8, label="[1], measured")
    ax.plot(f, db(a), color=ORANGE, label="published balun, openEMS")
    ax.plot(g, db(b), color=BLUE, lw=1.2, label="redesigned balun, openEMS")
    s11_axes(ax, xlim=(1, 15), ylim=(-40, 0))
    ax.set_xlabel("frequency (GHz)")
    ax.legend(loc="lower right", frameon=True, framealpha=1, edgecolor="0.8", fontsize=6.5)
    save(fig, "fig6_spiral")


def fig_pattern():
    p = pd.read_csv(PAPER / "fig11_pattern_10GHz.csv")
    d = pd.read_csv(RES / "spiral_full_patterns.csv")
    d = d[np.isclose(d.f_GHz, 10) & (d.plane == "H")]
    fig = plt.figure(figsize=(W, 2.7))
    ax = fig.add_subplot(projection="polar")
    ax.plot(np.radians(p.angle_deg), np.maximum(p.paper_sim_dB, -30), color=GREY, lw=1.3, label="[1], Fig. 11, CST")
    ax.plot(np.radians(d.theta_deg), np.maximum(d.E_dB, -30), color=BLUE, lw=1.1, label="this work, yz plane")
    ax.set_theta_zero_location("N")
    ax.set_rlim(-30, 0)
    ax.set_rticks([-30, -20, -10, 0])
    ax.set_rlabel_position(22)
    ax.tick_params(labelsize=6.5)
    ax.grid(True, color="0.8", lw=0.4)
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.1), ncol=2, frameon=False)
    save(fig, "fig7_pattern")


if __name__ == "__main__":
    fig_layout()
    fig_profile()
    fig_structure_b()
    fig_compare()
    fig_steps()
    fig_spiral()
    fig_pattern()
    print("\n".join(sorted(p.name for p in OUT.glob("*.png"))))
