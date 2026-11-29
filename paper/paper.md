::: {custom-style="PaperTitle"}
Full-Wave Reproduction and Klopfenstein Redesign of a Microstrip to Parallel Strip Balun
:::

::: {custom-style="PaperAuthors"}
Rushil Jain and Jainam Sonigara
:::

::: {custom-style="PaperAffil"}
Department of Electronics and Communication Engineering\
National Institute of Technology Karnataka, Surathkal, India
:::

::: {custom-style="PaperAbstract"}
*Abstract*—We rebuild the tapered microstrip to parallel strip balun of Vinayagamoorthy et al. in the open-source FDTD solver openEMS and check each of its published results, including the spiral antenna it was designed to feed. Built to the impedance profile stated in that paper, the back-to-back pair is matched from 1.78 GHz to 15 GHz, against 1.75 GHz in the original, and its insertion loss, current balance, antenna match and 10 GHz radiation pattern agree with the published data. A quasi-static solver written for this work shows that two rows of the published dimension table do not give their stated impedance; used as printed, they add two reflection peaks near 6 GHz. We then spend the same 70 mm × 18 mm board differently. A 60 mm Klopfenstein taper with a ripple of 0.12 replaces the 45 mm exponential taper and most of the idle parallel strip. One balun is then matched from 0.95 GHz and a back-to-back pair from 1.17 GHz, which covers the L, S, C and X bands, with a smaller phase error and lower loss than the original profile.
:::

::: {custom-style="PaperAbstract"}
*Index Terms*—Balun, FDTD, Klopfenstein taper, microstrip, parallel strip, spiral antenna.
:::

# I. Introduction

Vinayagamoorthy, Coetzee and Jayalath [1] presented a tapered microstrip to parallel strip balun on a 70 mm × 18 mm board and used it to feed a two-arm spiral antenna. Measured back to back, their balun keeps the return loss better than 10 dB from 1.75 GHz to 15 GHz.

A spiral suits wideband work because it is planar and keeps its impedance and pattern over a very wide band. It is also a balanced load. A self-complementary two-arm spiral presents about $\eta_0/2 \approx 188$ Ω at its terminals [2], so feeding it from a 50 Ω line needs a balun that converts both the mode and the impedance across the band. A tapered transition does this without any resonant part. The ground of a microstrip line is narrowed along its length until it is as wide as the top strip, and the unbalanced microstrip mode turns gradually into the balanced mode of a parallel strip line. Chebyshev [3] and Hecken [4] profiles have been used for such transitions; [1] used an exponential one.

This paper first reproduces the design of [1] in openEMS [5], a free finite-difference time-domain (FDTD) solver, and compares every result reported there with our simulation. It then redesigns the taper inside the same board so that the balun reaches 1 GHz, the bottom of the L band, which the original does not cover. Section II describes the geometry and a check of the published dimensions, Section III the simulation setup, Section IV the validation, Section V the redesign and Section VI the antenna.

# II. Balun Geometry

## A. Structure and Substrate

The balun is printed on RT/duroid 5880 ($\varepsilon_r = 2.2$, $h = 1.5748$ mm). A 50 Ω microstrip, 4.8 mm wide over an 18 mm ground and 5 mm long, feeds the taper. Along the taper both conductors narrow until they form a parallel strip line of 188 Ω. In [1] the impedance follows an exponential law up to 50 mm from the feed, and the last 20 mm is uniform parallel strip. Table I of [1] lists the two widths at seven positions. The loss tangent and copper thickness are not given in [1]; we used $\tan\delta = 0.0009$ from the substrate data sheet [6] and 35 µm copper.

## B. Cross-Section Solver

To relate widths and impedance we wrote a two-dimensional finite-difference solver for the cross-section, a strip of width $w$ on the top face over a conductor of width $w'$ on the bottom face. It finds the capacitance per unit length with the substrate, $C$, and with air in its place, $C_a$, and gives

$$ Z_0 = \frac{1}{c\sqrt{C\,C_a}}, \qquad \varepsilon_{\text{eff}} = \frac{C}{C_a}. $$

For microstrip lines from 1.2 mm to 4.8 mm wide it agrees with the closed-form expressions of Hammerstad and Jensen [7] to within 1.2 %. For a 0.88 mm parallel strip, compared with twice the impedance of a microstrip at half the height, the agreement is the same.

## C. Check of the Published Dimensions

The impedances in Table I of [1] follow $Z(z) = 50\,(188/50)^{z/50}$ Ω exactly. The widths do not always match them. Table I below gives, for each row, the stated impedance and the impedance our solver finds for the printed widths. Four rows agree within 5 %. At $z$ = 29.8 mm the printed widths give 132.5 Ω instead of 110 Ω, and at $z$ = 41.5 mm they give 139.9 Ω instead of 150 Ω. With a 1.2 mm strip, 110 Ω would need a bottom conductor about 6.3 mm wide. The 0.88 mm parallel strip comes out at 178 Ω; 188 Ω needs 0.786 mm.

Table: TABLE I|Rows of Table I in [1] and their computed impedance

| $z$ (mm) | $w$ / $w'$ (mm) | stated (Ω) | computed (Ω) |
|------:|:----------:|---------:|----------:|
| 5 | 4.8 / 18 | 50 | 50.6 |
| 12.7 | 2.6 / 16 | 70 | 73.4 |
| 22.2 | 1.76 / 7 | 90 | 92.3 |
| 29.8 | 1.2 / 2 | 110 | 132.5 |
| 41.5 | 1.1 / 1.8 | 150 | 139.9 |
| 46.2 | 0.92 / 0.98 | 170 | 171.4 |
| 50, 70 | 0.88 / 0.88 | 188 | 178.1 |

Built exactly to the printed widths, the back-to-back pair shows two reflection peaks that are absent from both curves in [1]: $-6.7$ dB between 5.42 GHz and 6.10 GHz, and $-9.0$ dB between 6.78 GHz and 7.13 GHz. A transmission-line model made from the same cross-sections predicts both. The impedance rises steeply near $z$ = 30 mm and again near 45 mm, and the two rises, 18 mm apart, reflect in phase near 6.2 GHz. We therefore took the stated impedance profile as the intended design. The widths were solved every 0.5 mm along the taper, with the ratio of bottom to top width falling as

$$ \frac{w'}{w} = 1 + 2.75\,(1-u)^2, $$

where $u$ runs from 0 at the start of the taper to 1 at its end, and the parallel strip was made 0.786 mm wide. This outline, drawn in Fig. 1(a), is called the published profile in the rest of the paper.

![Fig. 1. Top view of one balun with the top strip drawn over the bottom conductor. (a) Published profile, exponential over 45 mm. (b) Redesign, Klopfenstein over 60 mm.](figures/fig1_layout.png){width=3.4in}

# III. Simulation Setup

openEMS solves Maxwell's equations in the time domain on a rectilinear Yee grid [8]. A Gaussian pulse covering 0.5 GHz to 16 GHz gives the whole band from one run. The models were written from MATLAB, starting from the $(z, w, w')$ outline of each design. The copper is a 35 µm conducting sheet with $\sigma = 5.8 \times 10^7$ S/m, and the dielectric loss enters as a conductivity evaluated at 10 GHz. The mesh is 0.08 mm across the strips near the centre line, 0.4 mm along the line and six cells through the substrate. There is 20 mm of air and an eight-cell perfectly matched layer [9] on every side. A run stops once the field energy has fallen by 50 dB. The back-to-back models have 2.8 to 3.1 million cells and take 3 to 10 minutes on 16 threads.

As in [1], the two baluns of the back-to-back test are joined at their balanced ends. Microstrip ports sit on 10 mm of 50 Ω line beyond each board edge, with their reference planes moved to the edges. For a single balun the balanced end is closed by a 188 Ω lumped port. Current probes around the two strips, in the middle of the parallel strip section, give the current balance.

Two checks came before the balun runs. A uniform 50 Ω line in the same setup has a line impedance of 50.9 Ω to 53.2 Ω and $|S_{11}|$ below $-31.7$ dB from 1 GHz to 15 GHz. Making every cell 1.5 times smaller, which gives 6.7 million cells, moves the lower band edge of the back-to-back pair from 1.78 GHz to 1.77 GHz and changes $|S_{21}|$ by at most 0.12 dB.

# IV. Validation of the Published Design

## A. Back-to-Back Response

Fig. 2 compares our result for the published profile with the simulated and measured curves of [1]. $|S_{11}|$ stays below $-10$ dB from 1.78 GHz to 15 GHz, against 1.75 GHz to 15 GHz in [1], and its ripple follows the shape of the CST curve. The worst value inside the band of [1] is $-9.6$ dB, at its lower edge. Above 2 GHz the highest peak is $-11.0$ dB, at 3.15 GHz. $|S_{21}|$ never falls below $-0.98$ dB between 1.75 GHz and 15 GHz, well inside the 3 dB insertion loss quoted in [1].

![Fig. 2. Back-to-back $|S_{11}|$ of the published profile: our openEMS result and the CST and measured curves of [1].](figures/fig3_structure_b.png){width=3.4in}

## B. Balance, Surface Current and Structure A

Between 1.75 GHz and 15 GHz the currents in the two strips stay within 8.8° of antiphase and within 1.34 dB of each other, and the common-mode current is at least 21.8 dB below the differential current. At 2.5 GHz the surface current is symmetric about the centre line, as in Fig. 6 of [1]. Structure A of [1] has the same top strip over a ground that narrows linearly; we took its shape from the photograph in [1]. It rises to $-6.9$ dB between 2.88 GHz and 3.55 GHz and meets the $-10$ dB limit over 92.7 % of the band from 1.75 GHz to 15 GHz, against 99.6 % for structure B. Structure B is the better of the two, as [1] found.

## C. Length of the Balanced Section

According to [1], the response does not change when the parallel strip between the two baluns is lengthened. We simulated pairs with 40 mm and with 4 mm of parallel strip between them. Both are matched across the band, and $|S_{11}|^2 + |S_{21}|^2$ agrees within 0.43 dB. Above 10 GHz the longer pair loses 0.11 dB more on average, which is the conductor and dielectric loss of the extra 36 mm of line. The balanced section therefore adds no radiation of its own.

# V. Klopfenstein Redesign

## A. Aim

The published profile is matched from 1.78 GHz back to back and from 1.15 GHz as a single balun into 188 Ω. We wanted to reach 1 GHz while keeping the substrate, the 70 mm × 18 mm board, the 5 mm feed and the 188 Ω output.

## B. Taper Theory

By the theory of small reflections [10], a step from $Z$ to $Z + dZ$ reflects

$$ d\Gamma = \frac{(Z+dZ)-Z}{(Z+dZ)+Z} \approx \frac{dZ}{2Z} = \frac{1}{2}\,d(\ln Z), $$

and the reflection of the whole taper is the sum of these steps, each delayed by its round trip:

$$ \Gamma = \int_0^L e^{-2j\beta z}\, d\Gamma, \qquad \beta = \frac{2\pi f\sqrt{\varepsilon_{\text{eff}}}}{c}. $$

For the exponential taper this gives $|\Gamma| = \Gamma_0\,|\sin\beta L/\beta L|$, with $\Gamma_0 = \tfrac{1}{2}\ln(Z_L/Z_0) = 0.662$. The Klopfenstein taper [11] has the lowest passband reflection for a given length:

$$ \ln Z(z) = \frac{1}{2}\ln(Z_0 Z_L) + \frac{\Gamma_0}{\cosh A}\,A^2\,\varphi\!\left(\frac{2z}{L}-1,\,A\right), $$

where $\varphi(x, A) = \int_0^x I_1(A\sqrt{1-y^2})/(A\sqrt{1-y^2})\,dy$ and $\cosh A = \Gamma_0/\Gamma_m$. Its reflection,

$$ \Gamma(\beta L) = \Gamma_0\,e^{-j\beta L}\,\frac{\cos\sqrt{(\beta L)^2 - A^2}}{\cosh A}, $$

stays at or below the ripple $\Gamma_m$ for all $\beta L \ge A$.

## C. Choice of Length and Ripple

The 20 mm of parallel strip in [1] does no matching. We extended the taper to 60 mm and kept 5 mm of parallel strip at the balanced end. A larger $\Gamma_m$ gives a smaller $A$ and a lower cut-off, but more reflection inside the band, and in a back-to-back pair the two reflections can add up to $2\Gamma_m$. Table II compares four ripples with the transmission-line model. Going from 0.08 to 0.12 lowers the edge of a single balun from 1.15 GHz to 1.05 GHz and still leaves the pair 2.4 dB below $-10$ dB in the worst case. Going on to 0.15 gains only 0.05 GHz more and leaves a margin of 0.5 dB, so we chose $\Gamma_m = 0.12$, which gives $A = 2.393$.

Table: TABLE II|60 mm Klopfenstein taper, transmission-line model

| $\Gamma_m$ | $A$ | $2\Gamma_m$ (dB) | one balun from (GHz) | back to back from (GHz) |
|------:|------:|--------:|----------:|----------:|
| 0.08 | 2.803 | $-15.9$ | 1.15 | 1.30 |
| 0.10 | 2.578 | $-14.0$ | 1.10 | 1.30 |
| 0.12 | 2.393 | $-12.4$ | 1.05 | 1.25 |
| 0.15 | 2.165 | $-10.5$ | 1.00 | 1.20 |

## D. Synthesis

The cross-section solver was tabulated over 780 combinations of top width (0.4 mm to 6 mm) and bottom width (0.4 mm to 24 mm). At each of 121 points along the taper the width ratio follows (2), with $u$ now spanning the 60 mm taper, and the top width is solved so that the cross-section has the impedance given by (5). The steps of $\Gamma_m$ at the two ends of the profile, from 50.6 Ω to 56.4 Ω at the feed and from 166.7 Ω to 188 Ω at the parallel strip, are drawn as 0.05 mm transitions. Fig. 3 compares the two impedance profiles, and Fig. 1(b) shows the new outline.

![Fig. 3. Line impedance along the balun for the published profile and the redesign.](figures/fig2_profile.png){width=3.4in}

## E. Results

Both designs were simulated with identical settings (Fig. 4 and Table III). The redesigned pair is matched from 1.17 GHz to 15 GHz, a 12.8:1 band against 8.6:1 in [1], with a worst reflection of $-13.9$ dB above 1.75 GHz and at most 0.70 dB of insertion loss. A single redesigned balun into 188 Ω is matched from 0.95 GHz, so it covers the whole L band, and its worst reflection above 1.75 GHz improves from $-16.2$ dB to $-18.0$ dB. The strips are also better balanced. The phase error falls from 8.8° to 7.2°, and the common mode is 23.5 dB down instead of 21.8 dB.

![Fig. 4. $|S_{11}|$ of the published profile and the redesign. The shaded strip is the L band.](figures/fig4_compare.png){width=3.4in}

Table: TABLE III|Published profile and redesign in openEMS (worst values over 1.75 GHz to 15 GHz)

| | [1] | published | redesign |
|:--------------------|------:|-------:|-------:|
| back to back, matched from (GHz) | 1.75 | 1.78 | 1.17 |
| back to back, worst $\lvert S_{11}\rvert$ (dB) | | $-9.6$ | $-13.9$ |
| back to back, lowest $\lvert S_{21}\rvert$ (dB) | $> -3$ | $-0.98$ | $-0.70$ |
| one balun, matched from (GHz) | | 1.15 | 0.95 |
| one balun, worst $\lvert S_{11}\rvert$ (dB) | | $-16.2$ | $-18.0$ |
| phase error of strip currents (deg) | | 8.8 | 7.2 |
| common mode below differential (dB) | | 21.8 | 23.5 |
| largest share of power lost (%) | | 12.9 | 11.5 |

The back-to-back edge depends on single ripple peaks. The published profile has one peak of $-8.84$ dB at 1.63 GHz, and that peak alone puts its edge at 1.78 GHz. The single-balun edge, 1.15 GHz against 0.95 GHz, is the fairer measure of what the redesign gains.

To separate the two changes, we also simulated a 60 mm exponential taper and a 45 mm Klopfenstein taper (Fig. 5). As single baluns they are matched from 1.04 GHz and 1.14 GHz. The longer taper moves the edge the most; the 60 mm exponential version also starts at 50 Ω, without the small step at the feed of the published profile. The Klopfenstein profile on its own mainly lowers the reflection inside the band. Only the two together reach below 1 GHz. The simulation also agrees with (6). For $\varepsilon_{\text{eff}} \approx 1.85$, $\beta L = A$ falls at 1.40 GHz, and the single balun reaches the ripple level of $-18.4$ dB at 1.32 GHz.

![Fig. 5. $|S_{11}|$ of one balun into 188 Ω with the taper length and profile changed one at a time.](figures/fig5_steps.png){width=3.4in}

# VI. Spiral Antenna

The antenna of [1] is a self-complementary two-arm circular Archimedean spiral of eight turns. Its arm width, gap and inner radius are 0.86 mm and its outer radius 28.3 mm, on a 60 mm × 60 mm board of the same substrate. As in Fig. 9 of [1], the spiral and the balun were put in one model. The balun board stands under the centre of the spiral board, its strips continue through the spiral board to the inner ends of the arms, and a 50 Ω lumped port feeds the lower edge of the balun. The mesh is 0.1 mm at the centre of the spiral, with 40 mm of air on every side, about 20 million cells in all. The far field comes from the near-field to far-field transformation in openEMS.

Fed with 188 Ω across its arm ends, the spiral alone is matched from 1.65 GHz, close to the 1.69 GHz low-frequency limit given in [1]. With the published balun under it, the antenna is below $-10$ dB from 1.75 GHz to 15 GHz apart from $-9.4$ dB between 13.65 GHz and 13.90 GHz (Fig. 6); [1] measured 2.5 GHz to 15 GHz. Between 2 GHz and 5 GHz our curve follows the measured one, including its deep minimum near 3.5 GHz. With the redesigned balun the antenna is matched from 1.61 GHz to 15 GHz without a break. Its lower limit is now close to that of the spiral alone, which is set by the spiral's size.

![Fig. 6. Input $|S_{11}|$ of the spiral antenna fed through each balun, with the CST and measured curves of [1].](figures/fig6_spiral.png){width=3.4in}

The spiral radiates on both sides of its board, and up to 10 GHz its front and back lobes are within 1.2 dB of each other. We took the beamwidth as CST reports it, the width of the strongest lobe of each cut 3 dB below its peak. Table IV compares it with Table III of [1]. From 2 GHz to 6 GHz the E-plane beamwidth agrees within 3.7°, and from 3 GHz to 6 GHz the H-plane beamwidth within 6°. At 10 GHz, [1] also shows a simulated pattern, and our yz cut follows it within 2.4 dB rms (Fig. 7), with a front lobe of 66.9° against 66.8°. The 10 GHz entries of Table III in [1] are narrower than both lobes of that pattern. At 15 GHz our strongest lobe is 24° wide, against 42.6° and 34.4° in [1], where no pattern is shown. The peak directivity rises from 3.5 dBi at 2 GHz to 6.6 dBi at 10 GHz, and the beamwidths with the two baluns differ by at most 2° up to 10 GHz.

Table: TABLE IV|Half-power beamwidth (deg) in the E-plane (xz) and H-plane (yz)

| $f$ (GHz) | E, [1] | E, ours | H, [1] | H, ours |
|-----:|-----:|-----:|-----:|-----:|
| 2 | 94.6 | 97.3 | 81.8 | 93.8 |
| 2.5 | 93.5 | 94.4 | 78.5 | 95.2 |
| 3 | 86.4 | 85.8 | 78.3 | 81.9 |
| 4 | 73.3 | 73.3 | 70.2 | 76.1 |
| 5 | 64.9 | 62.2 | 67.1 | 64.9 |
| 6 | 61.0 | 57.3 | 60.7 | 59.2 |
| 10 | 53.8 | 64.5 | 47.3 | 76.3 |
| 15 | 42.6 | 24.2 | 34.4 | 22.5 |

![Fig. 7. Normalised far field (dB) of the antenna with the published balun at 10 GHz, over the simulated pattern of Fig. 11 in [1].](figures/fig7_pattern.png){width=3.0in}

# VII. Conclusion

Rebuilt in openEMS from its stated impedance profile, the balun of [1] reproduces the published band, insertion loss and current balance, the comparison of its two structures, the balanced-section test, the antenna match and the 10 GHz pattern. Two rows of the published dimension table do not match their stated impedance, and used as printed they add reflection peaks near 6 GHz. Spending 60 mm of the same board on a Klopfenstein taper with $\Gamma_m = 0.12$ lowers the start of the matched band from 1.15 GHz to 0.95 GHz for one balun and from 1.78 GHz to 1.17 GHz for a back-to-back pair. Balance and loss improve as well, and the gap in the antenna match near 13.8 GHz disappears. All results here come from simulation; building and measuring the redesigned balun is the next step. The simulation models and scripts are available online [12].

# References

::: {custom-style="PaperRef"}
[1] K. Vinayagamoorthy, J. Coetzee, and D. Jayalath, "Microstrip to parallel strip balun as spiral antenna feed," in *Proc. IEEE 75th Veh. Technol. Conf. (VTC Spring)*, Yokohama, Japan, 2012, pp. 1–5.
:::

::: {custom-style="PaperRef"}
[2] Y. Mushiake, "Self-complementary antennas," *IEEE Antennas Propag. Mag.*, vol. 34, no. 6, pp. 23–29, Dec. 1992.
:::

::: {custom-style="PaperRef"}
[3] R. Sefa and A. Maraj, "Analysis and design of microstrip to balanced stripline transitions," in *Proc. Telecommun. Informat., Electron. Signal Process.*, May 2011.
:::

::: {custom-style="PaperRef"}
[4] P. Carro, J. de Mingo, P. Garcia-Ducar, and C. Sanchez, "Synthesis of Hecken-tapered microstrip to parallel-strip baluns for UHF frequency band," in *IEEE MTT-S Int. Microw. Symp. Dig.*, Jun. 2011, pp. 1–4.
:::

::: {custom-style="PaperRef"}
[5] T. Liebig, *openEMS: A Free and Open Electromagnetic Field Solver Using the EC-FDTD Method*, ver. 0.37. [Online]. Available: https://www.openems.de
:::

::: {custom-style="PaperRef"}
[6] Rogers Corporation, *RT/duroid 5870/5880 High Frequency Laminates*, data sheet.
:::

::: {custom-style="PaperRef"}
[7] E. Hammerstad and Ø. Jensen, "Accurate models for microstrip computer-aided design," in *IEEE MTT-S Int. Microw. Symp. Dig.*, 1980, pp. 407–409.
:::

::: {custom-style="PaperRef"}
[8] K. S. Yee, "Numerical solution of initial boundary value problems involving Maxwell's equations in isotropic media," *IEEE Trans. Antennas Propag.*, vol. 14, no. 3, pp. 302–307, May 1966.
:::

::: {custom-style="PaperRef"}
[9] J.-P. Bérenger, "A perfectly matched layer for the absorption of electromagnetic waves," *J. Comput. Phys.*, vol. 114, no. 2, pp. 185–200, 1994.
:::

::: {custom-style="PaperRef"}
[10] D. M. Pozar, *Microwave Engineering*, 4th ed. Hoboken, NJ, USA: Wiley, 2012.
:::

::: {custom-style="PaperRef"}
[11] R. W. Klopfenstein, "A transmission line taper of improved design," *Proc. IRE*, vol. 44, no. 1, pp. 31–35, Jan. 1956.
:::

::: {custom-style="PaperRef"}
[12] R. Jain and J. Sonigara, "wideband-balun: openEMS models of a microstrip to parallel strip balun," 2026. [Online]. Available: https://github.com/RushilJ2603/wideband-balun
:::
