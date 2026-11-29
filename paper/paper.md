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
*Abstract*—The tapered microstrip to parallel strip balun of Vinayagamoorthy et al. was rebuilt in the open-source FDTD solver openEMS, and each result reported for it, including the response of the spiral antenna it feeds, was compared with our simulations. Built to the impedance profile stated in that paper, the back-to-back pair is matched from 1.78 GHz to 15 GHz (1.75 GHz in the original), and the insertion loss, current balance, antenna match and 10 GHz pattern agree with the published data. A quasi-static cross-section solver written for this work shows that two rows of the published dimension table do not give the impedance listed beside them; built as printed, they add two reflection peaks near 6 GHz. For the redesign the 70 mm × 18 mm board was kept and its length used differently: a 60 mm Klopfenstein taper with a ripple of 0.12 takes the place of the 45 mm exponential taper and most of the unused parallel strip. A single balun is then matched from 0.95 GHz and a back-to-back pair from 1.17 GHz, enough for the L, S, C and X bands, with a smaller phase error and lower loss than the original profile.
:::

::: {custom-style="PaperAbstract"}
*Index Terms*—Balun, FDTD, Klopfenstein taper, microstrip, parallel strip, spiral antenna.
:::

# I. Introduction

Vinayagamoorthy, Coetzee and Jayalath [1] described a tapered microstrip to parallel strip balun printed on a 70 mm × 18 mm board and used it to feed a two-arm spiral antenna; measured back to back, their balun keeps the return loss better than 10 dB from 1.75 GHz to 15 GHz.

Spirals are a common choice for wideband systems because they are planar and their impedance and pattern change little over a very wide band. They are, however, balanced loads with a high input impedance (about $\eta_0/2 \approx 188$ Ω for a self-complementary two-arm spiral [2]), so a feed from a 50 Ω line has to convert both the mode and the impedance across the whole band. Tapered transitions manage this without resonant elements. The ground of a microstrip line is narrowed along its length until it is as wide as the top strip, and over that length the unbalanced microstrip mode turns into the balanced mode of a parallel strip line. Chebyshev [3] and Hecken [4] profiles have been used for such transitions, while [1] chose an exponential one.

We had two aims. The first was to reproduce the design of [1] in openEMS [5], a free finite-difference time-domain (FDTD) solver, and to check each reported result against simulation; the CST solver used in [1] was not available to us. The second was to extend the balun down to 1 GHz, the lower edge of the L band, without making the board any larger.

# II. Balun Geometry

## A. Structure and Substrate

The balun is printed on RT/duroid 5880 ($\varepsilon_r = 2.2$, $h = 1.5748$ mm). At the unbalanced end a 50 Ω microstrip, 4.8 mm wide and 5 mm long, runs over an 18 mm ground, and from there both conductors narrow until they meet as a 188 Ω parallel strip. In [1] the impedance follows an exponential law up to 50 mm from the feed and the remaining 20 mm is plain parallel strip, with the two widths given at seven positions in Table I of [1]. Neither the loss tangent nor the copper thickness is stated there, so we took $\tan\delta = 0.0009$ from the substrate data sheet [6] and assumed 35 µm copper.

## B. Cross-Section Solver

Relating the widths to the impedance needs a cross-section solver, so we wrote a two-dimensional finite-difference one. The cross-section is a strip of width $w$ on the top face over a conductor of width $w'$ on the bottom face. From the capacitance per unit length with the substrate in place, $C$, and with air in its place, $C_a$, the solver gives

$$ Z_0 = \frac{1}{c\sqrt{C\,C_a}}, \qquad \varepsilon_{\text{eff}} = \frac{C}{C_a}. $$

For microstrip lines between 1.2 mm and 4.8 mm wide it is within 1.2 % of the closed-form expressions of Hammerstad and Jensen [7], and a 0.88 mm parallel strip, compared with twice the impedance of a microstrip at half the substrate height, agrees equally well.

## C. Check of the Published Dimensions

The impedances listed in Table I of [1] follow $Z(z) = 50\,(188/50)^{z/50}$ Ω exactly, but the widths printed beside them do not always produce those values. Our Table I puts each stated impedance next to what the solver finds for the printed widths. Four rows agree within 5 %. Two do not: at $z$ = 29.8 mm the widths give 132.5 Ω where 110 Ω is stated, and at $z$ = 41.5 mm they give 139.9 Ω where 150 Ω is stated. (With a 1.2 mm strip, 110 Ω would need a bottom conductor about 6.3 mm wide.) The 0.88 mm parallel strip itself comes out at 178 Ω, and 188 Ω needs 0.786 mm.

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

Built exactly to the printed widths, the simulated back-to-back pair has two reflection peaks that appear in neither curve of [1]: $-6.7$ dB between 5.42 GHz and 6.10 GHz, and $-9.0$ dB between 6.78 GHz and 7.13 GHz. A transmission-line model made from the same cross-sections, which shares nothing with the FDTD mesh, predicts both. They come from two steep rises in impedance, near $z$ = 30 mm and near 45 mm, which are 18 mm apart and so reflect in phase near 6.2 GHz. We therefore treated the stated impedance profile as the intended design and solved the widths every 0.5 mm along the taper, letting the ratio of bottom to top width fall as

$$ \frac{w'}{w} = 1 + 2.75\,(1-u)^2, $$

where $u$ goes from 0 at the start of the taper to 1 at its end. The parallel strip was made 0.786 mm wide. In the rest of the paper this outline, drawn in Fig. 1(a), is called the published profile.

![Fig. 1. Top view of one balun with the top strip drawn over the bottom conductor. (a) Published profile, exponential over 45 mm. (b) Redesign, Klopfenstein over 60 mm.](figures/fig1_layout.png){width=3.4in}

# III. Simulation Setup

openEMS steps Maxwell's equations in time on a rectilinear Yee grid [8], so a single Gaussian pulse from 0.5 GHz to 16 GHz yields the whole band in one run. Each model is generated by a MATLAB script from the $(z, w, w')$ outline of the design. Copper is represented as a 35 µm conducting sheet ($\sigma = 5.8 \times 10^7$ S/m) and dielectric loss as a conductivity evaluated at 10 GHz. Near the centre line the cells across the strips are 0.08 mm wide; along the line they are 0.4 mm, and the substrate is six cells thick. An eight-cell perfectly matched layer [9] sits behind 20 mm of air on every side, and a run ends once the field energy has dropped by 50 dB. With 2.8 to 3.1 million cells, a back-to-back model takes between 3 and 10 minutes on 16 threads.

For the back-to-back test the two baluns are joined at their balanced ends, as in [1]. Each port is a microstrip port on 10 mm of 50 Ω line outside the board, with its reference plane shifted back to the board edge; a single balun is instead closed at its balanced end by a 188 Ω lumped port. Current probes enclose each strip halfway along the parallel strip section and give the current balance.

Before any balun was simulated, a uniform 50 Ω line in the same setup gave a line impedance of 50.9 Ω to 53.2 Ω and $|S_{11}|$ below $-31.7$ dB from 1 GHz to 15 GHz. As a mesh check, the published design was run again with every cell 1.5 times smaller (6.7 million cells); the lower band edge of the back-to-back pair moved from 1.78 GHz to 1.77 GHz and $|S_{21}|$ changed by at most 0.12 dB.

# IV. Validation of the Published Design

## A. Back-to-Back Response

For the published profile, $|S_{11}|$ stays below $-10$ dB from 1.78 GHz to 15 GHz (1.75 GHz to 15 GHz in [1]), and its ripple has the same shape as the CST curve of [1] (Fig. 2). Inside the band of [1] the worst point is $-9.6$ dB, right at the lower edge; above 2 GHz no peak rises beyond $-11.0$ dB, the highest being at 3.15 GHz. Over the same band $|S_{21}|$ stays above $-0.98$ dB, well within the 3 dB insertion loss quoted in [1].

![Fig. 2. Back-to-back $|S_{11}|$ of the published profile: our openEMS result and the CST and measured curves of [1].](figures/fig3_structure_b.png){width=3.4in}

## B. Balance, Surface Current and Structure A

From 1.75 GHz to 15 GHz the two strip currents stay within 8.8° of antiphase and within 1.34 dB in amplitude, with the common-mode current at least 21.8 dB below the differential current. At 2.5 GHz the surface current is symmetric about the centre line, as in Fig. 6 of [1]. We also built structure A of [1], which has the same top strip over a linearly narrowing ground (its outline was taken from the photograph in [1]). Its $|S_{11}|$ rises to $-6.9$ dB between 2.88 GHz and 3.55 GHz, and it meets the $-10$ dB limit over 92.7 % of the band from 1.75 GHz to 15 GHz, against 99.6 % for structure B, which gives the same ranking as [1].

## C. Length of the Balanced Section

According to [1], lengthening the parallel strip between the two baluns leaves the response unchanged. We tried 40 mm and 4 mm. Both pairs are matched across the band and $|S_{11}|^2 + |S_{21}|^2$ differs between them by less than 0.43 dB; above 10 GHz the longer pair loses 0.11 dB more on average, which we attribute to the conductor and dielectric loss of the extra 36 mm of line. We see no sign that the balanced section radiates.

# V. Klopfenstein Redesign

## A. Aim

As a single balun into 188 Ω the published profile is matched from 1.15 GHz; back to back it is matched only from 1.78 GHz, which misses most of the L band. We wanted to reach 1 GHz with the substrate, the 70 mm × 18 mm board, the 5 mm feed and the 188 Ω output all unchanged.

## B. Taper Theory

By the theory of small reflections [10], a small step from $Z$ to $Z + dZ$ reflects

$$ d\Gamma = \frac{(Z+dZ)-Z}{(Z+dZ)+Z} \approx \frac{dZ}{2Z} = \frac{1}{2}\,d(\ln Z), $$

and the taper as a whole reflects the sum of all such steps, each delayed by its round trip:

$$ \Gamma = \int_0^L e^{-2j\beta z}\, d\Gamma, \qquad \beta = \frac{2\pi f\sqrt{\varepsilon_{\text{eff}}}}{c}. $$

For an exponential taper this works out to $|\Gamma| = \Gamma_0\,|\sin\beta L/\beta L|$, where $\Gamma_0 = \tfrac{1}{2}\ln(Z_L/Z_0) = 0.662$. Klopfenstein's taper [11] gives the lowest passband reflection for a given length; its profile is

$$ \ln Z(z) = \frac{1}{2}\ln(Z_0 Z_L) + \frac{\Gamma_0}{\cosh A}\,A^2\,\varphi\!\left(\frac{2z}{L}-1,\,A\right), $$

with $\varphi(x, A) = \int_0^x I_1(A\sqrt{1-y^2})/(A\sqrt{1-y^2})\,dy$ and $\cosh A = \Gamma_0/\Gamma_m$, and its reflection

$$ \Gamma(\beta L) = \Gamma_0\,e^{-j\beta L}\,\frac{\cos\sqrt{(\beta L)^2 - A^2}}{\cosh A}, $$

never exceeds the ripple $\Gamma_m$ once $\beta L \ge A$.

## C. Choice of Length and Ripple

Since the last 20 mm of the balun in [1] contributes nothing to the match, we lengthened the taper to 60 mm and left 5 mm of parallel strip at the balanced end. The ripple is a trade-off: a larger $\Gamma_m$ lowers $A$ and with it the cut-off, but lets more reflection through inside the band, and in a back-to-back pair the reflections of the two baluns can add up to $2\Gamma_m$. We ran the transmission-line model for four ripples on the 60 mm taper (Table II). Raising $\Gamma_m$ from 0.08 to 0.12 brings the single-balun edge down from 1.15 GHz to 1.05 GHz while the worst-case pair stays 2.4 dB below $-10$ dB; going on to 0.15 buys only another 0.05 GHz and cuts that margin to 0.5 dB. We settled on $\Gamma_m = 0.12$, for which $A = 2.393$.

Table: TABLE II|60 mm Klopfenstein taper, transmission-line model

| $\Gamma_m$ | $A$ | $2\Gamma_m$ (dB) | one balun from (GHz) | back to back from (GHz) |
|------:|------:|--------:|----------:|----------:|
| 0.08 | 2.803 | $-15.9$ | 1.15 | 1.30 |
| 0.10 | 2.578 | $-14.0$ | 1.10 | 1.30 |
| 0.12 | 2.393 | $-12.4$ | 1.05 | 1.25 |
| 0.15 | 2.165 | $-10.5$ | 1.00 | 1.20 |

## D. Synthesis

To synthesise the outline, the cross-section solver was first run over 780 combinations of top width (0.4 mm to 6 mm) and bottom width (0.4 mm to 24 mm) and the results tabulated. At each of 121 points along the taper the width ratio follows (2), with $u$ now spanning 60 mm, and the top width is found from the table so that the cross-section has the impedance required by (5). The Klopfenstein profile has small steps of $\Gamma_m$ at its two ends (50.6 Ω to 56.4 Ω at the feed and 166.7 Ω to 188 Ω at the parallel strip), which are drawn as 0.05 mm transitions. The new profile rises more gradually than the exponential one, over 60 mm instead of 45 mm (Fig. 3); its outline is shown in Fig. 1(b).

![Fig. 3. Line impedance along the balun for the published profile and the redesign.](figures/fig2_profile.png){width=3.4in}

## E. Results

With identical settings for both designs (Fig. 4 and Table III), the redesigned pair is matched from 1.17 GHz to 15 GHz. That is a 12.8:1 band, against 8.6:1 in [1], with a worst reflection of $-13.9$ dB above 1.75 GHz and an insertion loss that never exceeds 0.70 dB. One redesigned balun into 188 Ω is matched from 0.95 GHz, which takes in the whole L band, and above 1.75 GHz its worst reflection improves from $-16.2$ dB to $-18.0$ dB. The phase error of the strip currents drops from 8.8° to 7.2°, and the common mode ends up 23.5 dB below the differential mode rather than 21.8 dB.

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

Comparing back-to-back edges overstates the gain somewhat, because that edge is set by individual ripple peaks: the published profile has a single peak of $-8.84$ dB at 1.63 GHz, and that one peak is what places its edge at 1.78 GHz. The single-balun figures, 1.15 GHz against 0.95 GHz, are the fairer comparison.

To see how much each change contributes, we also simulated a 60 mm exponential taper and a 45 mm Klopfenstein taper (Fig. 5). As single baluns they are matched from 1.04 GHz and 1.14 GHz respectively, so the length has the larger effect, although the 60 mm exponential taper also starts at 50 Ω and so lacks the small step at the feed of the published profile. The Klopfenstein shape by itself mainly lowers the reflection inside the band, and it takes both changes together to get below 1 GHz. The result is consistent with (6) as well: with $\varepsilon_{\text{eff}} \approx 1.85$, $\beta L = A$ falls at 1.40 GHz, and the simulated single balun reaches the ripple level of $-18.4$ dB at 1.32 GHz.

![Fig. 5. $|S_{11}|$ of one balun into 188 Ω with the taper length and profile changed one at a time.](figures/fig5_steps.png){width=3.4in}

# VI. Spiral Antenna

The antenna in [1] is a self-complementary two-arm circular Archimedean spiral of eight turns, with arm width, gap and inner radius all 0.86 mm and an outer radius of 28.3 mm, on a 60 mm × 60 mm board of the same substrate. We modelled the spiral and the balun together, arranged as in Fig. 9 of [1]: the balun board stands below the centre of the spiral board, its strips pass through the spiral board to the inner ends of the arms, and a 50 Ω lumped port drives the lower edge of the balun. Cells are 0.1 mm at the centre of the spiral and there is 40 mm of air on each side, about 20 million cells in total. A plain Gaussian pulse left a static field in the substrate that decayed only through the substrate loss, so this model is driven with a sine-modulated Gaussian pulse that has no DC content. The far field is obtained with the near-field to far-field transformation in openEMS.

Driven with 188 Ω across its arm ends, the spiral alone is matched from 1.65 GHz, close to the 1.69 GHz low-frequency limit given in [1]. With the published balun underneath, the antenna stays below $-10$ dB from 1.75 GHz to 15 GHz except for a rise to $-9.4$ dB between 13.65 GHz and 13.90 GHz (Fig. 6), while the measured band in [1] is 2.5 GHz to 15 GHz. From 2 GHz to 5 GHz our curve tracks the measured one, deep minimum near 3.5 GHz included. Under the redesigned balun the antenna is matched from 1.61 GHz to 15 GHz with no gap, and its lower limit is then close to that of the spiral alone, which depends on the size of the spiral.

![Fig. 6. Input $|S_{11}|$ of the spiral antenna fed through each balun, with the CST and measured curves of [1].](figures/fig6_spiral.png){width=3.4in}

The spiral radiates on both sides of its board; up to 10 GHz the front and back lobes differ by less than 1.2 dB. We measured the beamwidth the way CST reports it, as the width of the strongest lobe of each cut at 3 dB below its peak, and set it beside Table III of [1] in our Table IV. In the E-plane the two agree within 3.7° from 2 GHz to 6 GHz, and in the H-plane within 6° from 3 GHz to 6 GHz. For 10 GHz, [1] also gives a simulated pattern, which our yz cut follows to within 2.4 dB rms (Fig. 7), with a front lobe 66.9° wide against 66.8°. The 10 GHz values in Table III of [1], however, are narrower than either lobe of that pattern. At 15 GHz our strongest lobe is 24° wide, compared with 42.6° and 34.4° in [1], for which no pattern is published. Peak directivity grows from 3.5 dBi at 2 GHz to 6.6 dBi at 10 GHz, and changing the balun alters the beamwidths by at most 2° up to 10 GHz.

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

![Fig. 7. Normalised far field (dB) of the antenna with the published balun at 10 GHz, over the simulated pattern of Fig. 11 in [1].](figures/fig7_pattern.png){width=2.55in}

# VII. Conclusion

Rebuilt in openEMS from its stated impedance profile, the balun of [1] agrees with the published back-to-back band, insertion loss and current balance, with the ranking of its two test structures and with the balanced-section test. The antenna it feeds agrees with the published match and 10 GHz pattern, and the beamwidths agree between 3 GHz and 6 GHz. Along the way we found that two rows of the published dimension table are inconsistent with their stated impedances; built as printed, they add reflection peaks near 6 GHz. Using 60 mm of the same board for a Klopfenstein taper with $\Gamma_m = 0.12$ moves the start of the matched band from 1.15 GHz to 0.95 GHz for one balun and from 1.78 GHz to 1.17 GHz for a back-to-back pair. It also improves the balance and loss slightly and closes the gap in the antenna match near 13.8 GHz. These results come from simulation only, and the next step is to build and measure the redesigned balun. The models and scripts are available online [12].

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
