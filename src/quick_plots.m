% Quick plots from the saved results. Click inside a section and press
% Ctrl+Enter to run it. Run the first section once, then any other.
% To plot another run, change run in the first section:
%   b2b_paper_B_stated      paper design, back to back
%   b2b_improved            improved design, back to back
%   single_paper_B_stated   paper design, one balun into 188 ohm
%   single_improved         improved design, one balun into 188 ohm
%   b2b_step_exp60          60 mm exponential taper, back to back
%   b2b_step_klop45         45 mm Klopfenstein taper, back to back
%   b2b_paper_B_stated_fine paper design on the finer mesh
% For single_* runs S21 is referred to 188 ohm.

%% Load a run
run = 'b2b_improved';
T = readtable(fullfile('..', 'results', [run '.csv']));
f = T.f_GHz;
s11 = T.s11_re + 1i*T.s11_im;
s21 = T.s21_re + 1i*T.s21_im;
itop = T.itop_re + 1i*T.itop_im;
ibot = T.ibot_re + 1i*T.ibot_im;

%% |S11| and |S21| in dB
figure; plot(f, 20*log10(abs(s11)), f, 20*log10(abs(s21)), 'LineWidth', 1.5);
yline(-10, ':'); grid on; xlabel('frequency (GHz)'); ylabel('dB');
legend('|S11|', '|S21|'); title(run, 'Interpreter', 'none');

%% Phase of S21
figure; plot(f, unwrap(angle(s21))*180/pi, 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('phase of S21 (deg)'); title(run, 'Interpreter', 'none');

%% VSWR
vswr = (1 + abs(s11)) ./ (1 - abs(s11));
figure; plot(f, vswr, 'LineWidth', 1.5); yline(2, ':'); ylim([1 5]);
grid on; xlabel('frequency (GHz)'); ylabel('VSWR'); title(run, 'Interpreter', 'none');

%% Input impedance at port 1 (50 ohm reference)
zin = 50 * (1 + s11) ./ (1 - s11);
figure; plot(f, real(zin), f, imag(zin), 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('ohm'); legend('resistance', 'reactance');
title(run, 'Interpreter', 'none');

%% Smith chart of S11 (normalised to 50 ohm)
figure; hold on; axis equal off;
t = linspace(0, 2*pi, 400);
grey = [0.75 0.75 0.75];
for r = [0 0.2 0.5 1 2 5]
    plot(r/(1 + r) + cos(t)/(1 + r), sin(t)/(1 + r), 'Color', grey);
end
for x = [0.2 0.5 1 2 5]
    for sx = [1 -1]
        g = 1 + 1i*sx/x + exp(1i*t)/x;
        g(abs(g) > 1.001) = NaN;
        plot(real(g), imag(g), 'Color', grey);
    end
end
plot([-1 1], [0 0], 'Color', grey);
plot(0.316*cos(t), 0.316*sin(t), 'k:');
plot(real(s11), imag(s11), 'LineWidth', 1.5);
title([run ': inside the dotted circle |S11| < -10 dB'], 'Interpreter', 'none');

%% Group delay of S21
gd = -diff(unwrap(angle(s21))) ./ diff(2*pi*f*1e9) * 1e9;
figure; plot(f(2:end), gd, 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('group delay (ns)'); title(run, 'Interpreter', 'none');

%% Power lost (radiated or absorbed): 1 - |S11|^2 - |S21|^2
figure; plot(f, 100*(1 - abs(s11).^2 - abs(s21).^2), 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('power lost (%)'); title(run, 'Interpreter', 'none');

%% Strip currents: phase difference and common mode rejection
figure;
subplot(2, 1, 1);
plot(f, mod(angle(itop ./ ibot)*180/pi, 360), 'LineWidth', 1.5); yline(180, ':'); ylim([150 210]);
grid on; ylabel('phase I_{top}/I_{bot} (deg)'); title(run, 'Interpreter', 'none');
subplot(2, 1, 2);
plot(f, 20*log10(abs((itop - ibot) ./ (itop + ibot))), 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('differential / common (dB)');

%% Compare |S11| of several runs
runs = {'b2b_paper_B_stated', 'b2b_improved'};
figure; hold on;
for k = 1:numel(runs)
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    plot(R.f_GHz, 20*log10(abs(R.s11_re + 1i*R.s11_im)), 'LineWidth', 1.5, 'DisplayName', runs{k});
end
yline(-10, ':', 'HandleVisibility', 'off'); grid on;
xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); legend('Interpreter', 'none');

%% Spiral antenna |S11| (spiral_full: paper design under it; spiral_full_improved: improved balun)
A = readtable(fullfile('..', 'results', 'spiral_full.csv'));
figure; plot(A.f_GHz, 20*log10(abs(A.s11_re + 1i*A.s11_im)), 'LineWidth', 1.5); yline(-10, ':');
grid on; xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); title('spiral antenna with the paper design');

%% Radiation pattern at one frequency (2, 2.5, 3, 4, 5, 6, 10 or 15 GHz)
fq = 10;
P = readtable(fullfile('..', 'results', 'spiral_full_patterns.csv'));
P = P(abs(P.f_GHz - fq) < 1e-3, :);
figure; pax = polaraxes; hold(pax, 'on');
for pl = {'E', 'H'}
    d = P(strcmp(P.plane, pl{1}), :);
    polarplot(pax, deg2rad(d.theta_deg), max(d.E_dB, -30), 'LineWidth', 1.5, 'DisplayName', [pl{1} '-plane']);
end
pax.ThetaZeroLocation = 'top'; pax.RLim = [-30 0];
legend(pax); title(pax, sprintf('%g GHz, normalised (dB)', fq));


%% Return loss
figure;
plot(f, -20*log10(abs(s11)), 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('return loss (dB)');
title(run, 'Interpreter', 'none');

%% Insertion loss
figure; plot(f, -20*log10(abs(s21)), 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('insertion loss (dB)'); title(run, 'Interpreter', 'none');

%% |S11| as a plain number (reflection coefficient)
figure; plot(f, abs(s11), 'LineWidth', 1.5); yline(0.316, ':');
grid on; xlabel('frequency (GHz)'); ylabel('|\Gamma| = |S11|'); title([run ': below the dotted line = below -10 dB'], 'Interpreter', 'none');

%% Phase of S11
figure; plot(f, angle(s11)*180/pi, 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('phase of S11 (deg)'); title(run, 'Interpreter', 'none');

%% Real and imaginary parts of S11 and S21
figure;
subplot(2, 1, 1); plot(f, real(s11), f, imag(s11), 'LineWidth', 1.2); grid on;
legend('Re S11', 'Im S11'); title(run, 'Interpreter', 'none');
subplot(2, 1, 2); plot(f, real(s21), f, imag(s21), 'LineWidth', 1.2); grid on;
legend('Re S21', 'Im S21'); xlabel('frequency (GHz)');

%% Power reflected, transmitted and lost (percent of input)
pr = 100*abs(s11).^2;
pt = 100*abs(s21).^2;
figure; plot(f, pr, f, pt, f, 100 - pr - pt, 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('% of input power');
legend('reflected', 'transmitted', 'lost'); title(run, 'Interpreter', 'none');

%% Mismatch loss
figure; plot(f, -10*log10(1 - abs(s11).^2), 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('mismatch loss (dB)'); title(run, 'Interpreter', 'none');

%% Input admittance at port 1
yin = (1 - s11) ./ (1 + s11) / 50;
figure; plot(f, 1e3*real(yin), f, 1e3*imag(yin), 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('mS'); legend('conductance', 'susceptance');
title(run, 'Interpreter', 'none');

%% Zoom on the L band (1 to 2 GHz, shaded)
figure; xregion(1, 2, 'FaceColor', [0.9 0.9 0.9]); hold on;
plot(f, 20*log10(abs(s11)), 'LineWidth', 1.5); yline(-10, ':'); xlim([0.5 2.5]);
grid on; xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); title(run, 'Interpreter', 'none');

%% Strip current magnitudes
figure; plot(f, 20*log10(abs(itop)), f, 20*log10(abs(ibot)), 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('current (dB, arbitrary reference)');
legend('|I_{top}|', '|I_{bot}|'); title(run, 'Interpreter', 'none');

%% Amplitude imbalance of the strip currents
figure; plot(f, 20*log10(abs(itop ./ ibot)), 'LineWidth', 1.5); yline(0, ':'); ylim([-3 3]);
grid on; xlabel('frequency (GHz)'); ylabel('|I_{top} / I_{bot}| (dB)'); title(run, 'Interpreter', 'none');

%% Phase error of the strip currents (departure from 180 degrees)
figure; plot(f, abs(mod(angle(itop ./ ibot)*180/pi, 360) - 180), 'LineWidth', 1.5); xlim([1 15]);
grid on; xlabel('frequency (GHz)'); ylabel('phase error (deg)'); title(run, 'Interpreter', 'none');

%% Key numbers of this run (printed in the Command Window)
s = 20*log10(abs(s11));
k = find(f <= 15 & s >= -10, 1, 'last');
if isempty(k), lo = f(1); else, lo = interp1(s([k k+1]), f([k k+1]), -10); end
band = f >= lo & f <= 15;
fprintf('%s\n', run);
fprintf('  |S11| < -10 dB from %.2f to 15 GHz (bandwidth ratio %.1f : 1)\n', lo, 15/lo);
fprintf('  worst |S11| in that band:  %.1f dB\n', max(s(band)));
fprintf('  lowest |S21| in that band: %.2f dB\n', min(20*log10(abs(s21(band)))));
fprintf('  largest phase error:       %.1f deg\n', max(abs(mod(angle(itop(band) ./ ibot(band))*180/pi, 360) - 180)));
fprintf('  largest power lost:        %.1f %%\n', max(100*(1 - abs(s11(band)).^2 - abs(s21(band)).^2)));

%% Compare |S21| of several runs
runs = {'b2b_paper_B_stated', 'b2b_improved'};
figure; hold on;
for k = 1:numel(runs)
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    plot(R.f_GHz, 20*log10(abs(R.s21_re + 1i*R.s21_im)), 'LineWidth', 1.5, 'DisplayName', runs{k});
end
grid on; xlabel('frequency (GHz)'); ylabel('|S21| (dB)'); ylim([-3 0]); legend('Interpreter', 'none');

%% Compare strip current phase of several runs
runs = {'b2b_paper_B_stated', 'b2b_improved'};
figure; hold on;
for k = 1:numel(runs)
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    r = (R.itop_re + 1i*R.itop_im) ./ (R.ibot_re + 1i*R.ibot_im);
    plot(R.f_GHz, mod(angle(r)*180/pi, 360), 'LineWidth', 1.5, 'DisplayName', runs{k});
end
yline(180, ':', 'HandleVisibility', 'off'); xlim([1 15]); ylim([160 200]);
grid on; xlabel('frequency (GHz)'); ylabel('phase I_{top}/I_{bot} (deg)'); legend('Interpreter', 'none');

%% Back to back against one balun (same design)
runs = {'b2b_improved', 'single_improved'};
figure; hold on;
for k = 1:numel(runs)
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    plot(R.f_GHz, 20*log10(abs(R.s11_re + 1i*R.s11_im)), 'LineWidth', 1.5, 'DisplayName', runs{k});
end
yline(-10, ':', 'HandleVisibility', 'off'); grid on;
xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); legend('Interpreter', 'none');

%% One change at a time (one balun into 188 ohm)
runs = {'single_paper_B_stated', 'single_step_exp60', 'single_step_klop45', 'single_improved'};
names = {'paper: exponential, 45 mm', 'longer: exponential, 60 mm', 'shape: Klopfenstein, 45 mm', 'both: Klopfenstein, 60 mm'};
figure; hold on;
for k = 1:numel(runs)
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    plot(R.f_GHz, 20*log10(abs(R.s11_re + 1i*R.s11_im)), 'LineWidth', 1.5, 'DisplayName', names{k});
end
yline(-10, ':', 'HandleVisibility', 'off'); xlim([0.6 4]); ylim([-35 0]); grid on;
xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); legend('Location', 'southeast');

%% Mesh check: paper design on three meshes
runs = {'live_paper', 'b2b_paper_B_stated', 'b2b_paper_B_stated_fine'};
names = {'coarse, 0.67 M cells', 'normal, 2.84 M cells', 'fine, 6.73 M cells'};
figure; hold on;
for k = 1:numel(runs)
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    plot(R.f_GHz, 20*log10(abs(R.s11_re + 1i*R.s11_im)), 'LineWidth', 1.5, 'DisplayName', names{k});
end
yline(-10, ':', 'HandleVisibility', 'off'); grid on;
xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); legend;

%% Mesh check: band edge against number of cells
runs = {'live_paper', 'b2b_paper_B_stated', 'b2b_paper_B_stated_fine'};
cells = [0.67 2.84 6.73];
edge = zeros(1, 3);
for k = 1:3
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    sr = 20*log10(abs(R.s11_re + 1i*R.s11_im));
    j = find(R.f_GHz <= 15 & sr >= -10, 1, 'last');
    edge(k) = interp1(sr([j j+1]), R.f_GHz([j j+1]), -10);
end
figure; plot(cells, edge, 'o-', 'LineWidth', 1.5, 'MarkerFaceColor', 'auto'); ylim([1.6 1.9]);
grid on; xlabel('cells (millions)'); ylabel('band starts at (GHz)'); title('paper design back to back');

%% Structure A against structure B
runs = {'b2b_paper_A_stated', 'b2b_paper_B_stated'};
names = {'structure A (ground narrows linearly)', 'structure B (paper design)'};
figure; hold on;
for k = 1:numel(runs)
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    plot(R.f_GHz, 20*log10(abs(R.s11_re + 1i*R.s11_im)), 'LineWidth', 1.5, 'DisplayName', names{k});
end
yline(-10, ':', 'HandleVisibility', 'off'); grid on;
xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); legend;

%% 40 mm against 4 mm of parallel strip in the middle
runs = {'b2b_paper_B_stated', 'b2b_paper_B_stated_short'};
names = {'40 mm', '4 mm'};
figure;
for k = 1:2
    R = readtable(fullfile('..', 'results', [runs{k} '.csv']));
    a = abs(R.s11_re + 1i*R.s11_im); b = abs(R.s21_re + 1i*R.s21_im);
    subplot(2, 1, 1); hold on; plot(R.f_GHz, 20*log10(b), 'LineWidth', 1.5, 'DisplayName', names{k});
    subplot(2, 1, 2); hold on; plot(R.f_GHz, 10*log10(a.^2 + b.^2), 'LineWidth', 1.5, 'DisplayName', names{k});
end
subplot(2, 1, 1); grid on; ylabel('|S21| (dB)'); ylim([-3 0]); legend; title('paper design, length of the balanced section');
subplot(2, 1, 2); grid on; ylabel('|S11|^2 + |S21|^2 (dB)'); xlabel('frequency (GHz)'); ylim([-1.5 0]);

%% Our result against the paper's CST and measured curves (Fig. 7(d))
P = readtable(fullfile('..', 'data', 'paper', 'fig7d_structure_B.csv'));
R = readtable(fullfile('..', 'results', 'b2b_paper_B_stated.csv'));
figure; hold on;
plot(P.f_GHz, P.paper_sim_s11_dB, '--', 'LineWidth', 1.3, 'DisplayName', 'paper, CST');
plot(P.f_GHz, P.paper_meas_s11_dB, 'LineWidth', 1.1, 'DisplayName', 'paper, measured');
plot(R.f_GHz, 20*log10(abs(R.s11_re + 1i*R.s11_im)), 'LineWidth', 1.8, 'DisplayName', 'ours, openEMS');
yline(-10, ':', 'HandleVisibility', 'off'); xlim([0.5 15]); ylim([-50 0]); grid on;
xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); legend; title('structure B back to back');

%% Impedance along the taper
A = readtable(fullfile('..', 'results', 'profile_paper_B_stated.csv'));
B = readtable(fullfile('..', 'results', 'profile_improved.csv'));
figure; plot(A.z_mm, A.Z_ohm, B.z_mm, B.Z_ohm, 'LineWidth', 1.8);
grid on; xlabel('distance from the 50 \Omega end (mm)'); ylabel('line impedance (\Omega)');
legend('paper design, exponential', 'improved, Klopfenstein', 'Location', 'southeast');

%% Conductor widths along the taper
A = readtable(fullfile('..', 'results', 'profile_paper_B_stated.csv'));
B = readtable(fullfile('..', 'results', 'profile_improved.csv'));
figure; semilogy(A.z_mm, A.w_mm, A.z_mm, A.wb_mm, '--', B.z_mm, B.w_mm, B.z_mm, B.wb_mm, '--', 'LineWidth', 1.5);
grid on; xlabel('distance from the 50 \Omega end (mm)'); ylabel('width (mm)');
legend('paper design, top strip', 'paper design, ground', 'improved, top strip', 'improved, ground');

%% Effective permittivity along the taper
A = readtable(fullfile('..', 'results', 'profile_paper_B_stated.csv'));
B = readtable(fullfile('..', 'results', 'profile_improved.csv'));
figure; plot(A.z_mm, A.eeff, B.z_mm, B.eeff, 'LineWidth', 1.5);
grid on; xlabel('distance from the 50 \Omega end (mm)'); ylabel('\epsilon_{eff}');
legend('paper design', 'improved');

%% Top view of the outline (set design to improved or paper_B_stated)
design = 'improved';
g = readmatrix(fullfile('..', 'geometry', [design '.csv']));
z = g(:, 1); w = g(:, 2); wb = g(:, 3);
figure; hold on;
fill([z; flipud(z)], [wb; -flipud(wb)]/2, [0.85 0.85 0.85]);
fill([z; flipud(z)], [w; -flipud(w)]/2, [0.85 0.5 0.2]);
axis equal; grid on; xlabel('z (mm)'); ylabel('y (mm)');
legend('ground (bottom face)', 'strip (top face)'); title([design ', seen from above'], 'Interpreter', 'none');

%% Taper theory: |Gamma| from the formulas (one taper, eps_eff = 1.85)
fq = linspace(0.2, 6, 600)*1e9;
c = 299792458; ee = 1.85; G0 = 0.5*log(188/50); gm = 0.12; A = acosh(G0/gm);
bl45 = 2*pi*fq*sqrt(ee)/c*0.045;
bl60 = 2*pi*fq*sqrt(ee)/c*0.060;
gexp = G0*abs(sin(bl45) ./ bl45);
gk = G0*abs(cos(sqrt(complex(bl60.^2 - A^2))))/cosh(A);
figure; plot(fq/1e9, 20*log10(gexp), fq/1e9, 20*log10(gk), 'LineWidth', 1.5);
yline(-10, ':'); yline(20*log10(gm), '--', '\Gamma_m = 0.12');
xline(A*c/(2*pi*0.060*sqrt(ee))/1e9, ':', '\beta L = A');
grid on; xlabel('frequency (GHz)'); ylabel('|\Gamma| (dB)'); ylim([-40 0]);
legend('exponential, 45 mm', 'Klopfenstein, 60 mm', 'Location', 'northeast');

%% Klopfenstein: effect of the ripple Gamma_m (formula, 60 mm)
fq = linspace(0.2, 6, 600)*1e9;
c = 299792458; ee = 1.85; G0 = 0.5*log(188/50);
bl = 2*pi*fq*sqrt(ee)/c*0.060;
figure; hold on;
for gm = [0.08 0.10 0.12 0.15]
    A = acosh(G0/gm);
    plot(fq/1e9, 20*log10(G0*abs(cos(sqrt(complex(bl.^2 - A^2))))/cosh(A)), 'LineWidth', 1.5, ...
        'DisplayName', sprintf('\\Gamma_m = %.2f, A = %.3f', gm, A));
end
yline(-10, ':', 'HandleVisibility', 'off'); grid on; ylim([-40 0]);
xlabel('frequency (GHz)'); ylabel('|\Gamma| (dB)'); legend;

%% Line model against openEMS (improved design)
L = readtable(fullfile('..', 'results', 'linemodel_improved.csv'));
B = readtable(fullfile('..', 'results', 'b2b_improved.csv'));
S = readtable(fullfile('..', 'results', 'single_improved.csv'));
figure;
subplot(2, 1, 1); plot(L.f_GHz, L.b2b_s11_dB, '--', B.f_GHz, 20*log10(abs(B.s11_re + 1i*B.s11_im)), 'LineWidth', 1.4);
yline(-10, ':'); grid on; ylim([-50 0]); ylabel('|S11| (dB)'); legend('line model', 'openEMS'); title('back to back');
subplot(2, 1, 2); plot(L.f_GHz, L.single_s11_dB, '--', S.f_GHz, 20*log10(abs(S.s11_re + 1i*S.s11_im)), 'LineWidth', 1.4);
yline(-10, ':'); grid on; ylim([-50 0]); ylabel('|S11| (dB)'); xlabel('frequency (GHz)'); title('one balun into 188 \Omega');

%% Taper length and Gamma_m sweep (line model)
S = readtable(fullfile('..', 'results', 'improved_sweep.csv'));
S = S(S.p == 2, :);
figure;
for k = 1:2
    subplot(1, 2, k); hold on;
    for Lt = [45 55 60]
        d = S(S.Lt == Lt, :);
        if k == 1, y = d.single_lo_GHz; else, y = d.b2b_lo_GHz; end
        plot(d.gm, y, 'o-', 'LineWidth', 1.5, 'DisplayName', sprintf('%g mm taper', Lt));
    end
    grid on; xlabel('\Gamma_m'); ylabel('band starts at (GHz)'); legend;
    if k == 1, title('one balun into 188 \Omega'); else, title('back to back'); end
end

%% Plain 50 ohm line check
C = readtable(fullfile('..', 'results', 'check_msl.csv'));
figure;
subplot(2, 1, 1); plot(C.f_GHz, C.Z0_ohm, 'LineWidth', 1.5); grid on; ylim([45 55]);
ylabel('line impedance (\Omega)'); title('plain 50 \Omega line, same setup as the balun');
subplot(2, 1, 2); plot(C.f_GHz, C.s11_dB, 'LineWidth', 1.5); grid on;
ylabel('|S11| (dB)'); xlabel('frequency (GHz)');

%% Spiral antenna: both baluns, the spiral alone and the paper's curves (Fig. 10)
P = readtable(fullfile('..', 'data', 'paper', 'fig10_spiral.csv'));
names = {'spiral_full', 'with the paper design'; 'spiral_full_improved', 'with the improved balun'; ...
    'spiral_lumped', 'spiral alone, 188 \Omega feed'};
figure; hold on;
plot(P.f_GHz, P.paper_sim_s11_dB, '--', 'LineWidth', 1.2, 'DisplayName', 'paper, CST');
plot(P.f_GHz, P.paper_meas_s11_dB, 'LineWidth', 1.0, 'DisplayName', 'paper, measured');
for k = 1:3
    R = readtable(fullfile('..', 'results', [names{k, 1} '.csv']));
    plot(R.f_GHz, 20*log10(abs(R.s11_re + 1i*R.s11_im)), 'LineWidth', 1.6, 'DisplayName', names{k, 2});
end
yline(-10, ':', 'HandleVisibility', 'off'); ylim([-40 0]); grid on;
xlabel('frequency (GHz)'); ylabel('|S11| (dB)'); legend;

%% Spiral antenna: VSWR at the 50 ohm input
R = readtable(fullfile('..', 'results', 'spiral_full.csv'));
a = abs(R.s11_re + 1i*R.s11_im);
figure; plot(R.f_GHz, (1 + a) ./ (1 - a), 'LineWidth', 1.5); yline(2, ':'); ylim([1 5]);
grid on; xlabel('frequency (GHz)'); ylabel('VSWR'); title('spiral antenna with the paper design');

%% Spiral antenna: Smith chart of the input (50 ohm)
R = readtable(fullfile('..', 'results', 'spiral_full.csv'));
gam = R.s11_re + 1i*R.s11_im;
figure; hold on; axis equal off;
t = linspace(0, 2*pi, 400);
grey = [0.75 0.75 0.75];
for r = [0 0.2 0.5 1 2 5]
    plot(r/(1 + r) + cos(t)/(1 + r), sin(t)/(1 + r), 'Color', grey);
end
for x = [0.2 0.5 1 2 5]
    for sx = [1 -1]
        g = 1 + 1i*sx/x + exp(1i*t)/x;
        g(abs(g) > 1.001) = NaN;
        plot(real(g), imag(g), 'Color', grey);
    end
end
plot([-1 1], [0 0], 'Color', grey);
plot(0.316*cos(t), 0.316*sin(t), 'k:');
plot(real(gam), imag(gam), 'LineWidth', 1.5);
title('spiral antenna with the paper design: inside the dotted circle |S11| < -10 dB');

%% Beamwidth against frequency (paper Table III against ours)
H = readtable(fullfile('..', 'results', 'spiral_full_hpbw.csv'));
fp = [2 2.5 3 4 5 6 10 15];
Ep = [94.6 93.5 86.4 73.3 64.9 61.0 53.8 42.6];
Hp = [81.8 78.5 78.3 70.2 67.1 60.7 47.3 34.4];
figure; plot(H.f_GHz, H.hpbw_E_main_deg, 'o-', H.f_GHz, H.hpbw_H_main_deg, 's-', fp, Ep, 'o--', fp, Hp, 's--', 'LineWidth', 1.4);
grid on; xlabel('frequency (GHz)'); ylabel('half-power beamwidth (deg)');
legend('ours, E-plane', 'ours, H-plane', 'paper, E-plane', 'paper, H-plane');

%% Peak directivity against frequency
D1 = readtable(fullfile('..', 'results', 'spiral_full_hpbw.csv'));
D2 = readtable(fullfile('..', 'results', 'spiral_full_improved_hpbw.csv'));
figure; plot(D1.f_GHz, D1.Dmax_dBi, 'o-', D2.f_GHz, D2.Dmax_dBi, 's-', 'LineWidth', 1.5);
grid on; xlabel('frequency (GHz)'); ylabel('peak directivity (dBi)');
legend('with the paper design', 'with the improved balun', 'Location', 'northwest');

%% Pattern at 10 GHz against the paper's Fig. 11
F = readtable(fullfile('..', 'data', 'paper', 'fig11_pattern_10GHz.csv'));
P = readtable(fullfile('..', 'results', 'spiral_full_patterns.csv'));
d = P(abs(P.f_GHz - 10) < 1e-3 & strcmp(P.plane, 'H'), :);
figure; pax = polaraxes; hold(pax, 'on');
polarplot(pax, deg2rad(F.angle_deg), max(F.paper_sim_dB, -30), 'LineWidth', 1.8, 'DisplayName', 'paper Fig. 11 (CST)');
polarplot(pax, deg2rad(d.theta_deg), max(d.E_dB, -30), 'LineWidth', 1.5, 'DisplayName', 'ours, yz plane');
pax.ThetaZeroLocation = 'top'; pax.RLim = [-30 0];
legend(pax); title(pax, '10 GHz, normalised (dB)');

%% Pattern in one plane at every frequency (set plane to E or H)
plane = 'E';
P = readtable(fullfile('..', 'results', 'spiral_full_patterns.csv'));
figure; pax = polaraxes; hold(pax, 'on');
for fq = [2 3 5 10 15]
    d = P(abs(P.f_GHz - fq) < 1e-3 & strcmp(P.plane, plane), :);
    polarplot(pax, deg2rad(d.theta_deg), max(d.E_dB, -30), 'LineWidth', 1.3, 'DisplayName', sprintf('%g GHz', fq));
end
pax.ThetaZeroLocation = 'top'; pax.RLim = [-30 0];
legend(pax); title(pax, [plane '-plane, normalised (dB)']);

%% Pattern as a rectangular plot (dB against angle)
fq = 10;
P = readtable(fullfile('..', 'results', 'spiral_full_patterns.csv'));
figure; hold on;
for pl = {'E', 'H'}
    d = P(abs(P.f_GHz - fq) < 1e-3 & strcmp(P.plane, pl{1}), :);
    plot(d.theta_deg, d.E_dB, 'LineWidth', 1.5, 'DisplayName', [pl{1} '-plane']);
end
yline(-3, ':', '-3 dB', 'HandleVisibility', 'off'); ylim([-40 0]); xlim([-180 180]); grid on;
xlabel('angle from the spiral axis (deg)'); ylabel('normalised |E| (dB)'); legend; title(sprintf('%g GHz', fq));

%% Pattern: paper design against improved balun (one frequency, one plane)
fq = 10; plane = 'E';
names = {'spiral_full', 'with the paper design'; 'spiral_full_improved', 'with the improved balun'};
figure; pax = polaraxes; hold(pax, 'on');
for k = 1:2
    P = readtable(fullfile('..', 'results', [names{k, 1} '_patterns.csv']));
    d = P(abs(P.f_GHz - fq) < 1e-3 & strcmp(P.plane, plane), :);
    polarplot(pax, deg2rad(d.theta_deg), max(d.E_dB, -30), 'LineWidth', 1.5, 'DisplayName', names{k, 2});
end
pax.ThetaZeroLocation = 'top'; pax.RLim = [-30 0];
legend(pax); title(pax, sprintf('%g GHz, %s-plane, normalised (dB)', fq, plane));

%% Field in three cross-sections at 5 GHz (improved design)
D = load(fullfile('..', 'results', 'movie_improved.mat'));
where = {'z = 2.5 mm (microstrip)', 'z = 35 mm (taper)', 'z = 67.5 mm (parallel strip)'};
figure;
for k = 1:3
    y = D.(sprintf('y%d', k)); z = D.(sprintf('z%d', k));
    m = sqrt(D.(sprintf('Ey%d', k)).^2 + D.(sprintf('Ez%d', k)).^2);
    subplot(1, 3, k); imagesc(y, z, 20*log10(m'/max(m(:)) + 1e-6)); axis xy;
    clim([-30 0]); xlim([-6 6]); ylim([-2.5 4]); xlabel('y (mm)'); ylabel('z (mm)'); title(where{k});
end
colormap(turbo); colorbar;

%% Pulse snapshot at one moment (improved design, set t_show in ns, 0.07 to 1.36)
t_show = 0.6;
D = load(fullfile('..', 'results', 'movie_improved.mat'));
[~, i] = min(abs(D.t_ns - t_show));
figure; imagesc(D.x, D.y, double(D.Ez(:, :, i))'/127); axis xy; clim([-1 1]);
colormap([linspace(0.1, 1, 64)' linspace(0.3, 1, 64)' ones(64, 1); ones(64, 1) linspace(1, 0.2, 64)' linspace(1, 0.1, 64)']);
colorbar; pbaspect([4.6 1 1]); xlabel('x (mm)'); ylabel('y (mm)');
title(sprintf('E_z in the substrate at t = %.2f ns', D.t_ns(i)));
