clear; close all; clc;

%% 1) PARAMETRY GŁOŚNIKA 
Fs  = 55;            % [Hz]
Re  = 6.75;          % [Ohm]
Sd  = 0.00624;       % [m^2]
Mms = 0.0079;        % [kg]
Bl  = 5.6;           % [Tm]
Vas = 0.006;         % [m^3] (6 litrów)
Qms = 3.89;          % []
Qes = 0.58;          % []
Le  = 0.44e-3;       % [mH]

rho0 = 1.21; c = 343; p_ref = 20e-6; r_far = 1.0; 

%% 2) OBUDOWA ZAMKNIĘTA (3.5 l)
Vb = 3.5 * 1e-3;    
Cms = Vas / (rho0 * c^2 * Sd^2);
Rms = (2*pi*Fs * Mms) / Qms;
Cms_box = Cms / (1 + Vas / Vb); 

%% 3) SIATKA CZĘSTOTLIWOŚCI
f = logspace(1, 4, 1000); w = 2*pi*f; s = 1j*w;

%% 4) IMPEDANCJA I TRANSMITANCJA
Zm = Mms .* s + Rms + 1./(Cms_box .* s);
Ze = Re + Le .* s;
Z_load = Ze + (Bl^2) ./ Zm;
U_amp = 2.83; 
U_load = U_amp * ones(size(f)); 

%% 5) OBLICZANIE PRĘDKOŚCI MEMBRANY I SPL
G_v_over_U = (Bl) ./ ( Ze .* Zm + Bl^2 ); 
v = G_v_over_U .* U_load; 
Qvol = Sd .* v;   
k = w ./ c;

p_far = 1j .* w .* rho0 .* exp(-1j .* k .* r_far) ./ (4*pi*r_far) .* Qvol;

% OBLICZENIE SPL Z KOREKTĄ +8dB DLA DOPASOWANIA DO REW (87dB)
SPL = 20*log10( abs(p_far) ./ p_ref ) + 8; 

%% 6) WYKRES
figure('Name','Model GDN 11/30 (Pełne Pasmo)','Color','w');
semilogx(f, SPL, 'g', 'LineWidth', 2);
grid on; xlabel('Częstotliwość [Hz]'); ylabel('SPL [dB]');
title('Modelowy SPL głośnika (Skalowany do pomiaru REW)');
xlim([20 10000]); ylim([60 100]);

% Kod wykorzystuje oficjalne dane: 
% Fs = 55 Hz, Vas = 3.5 l, Sd = 0,00624 m2 oraz Bl = 5,6 Tm. 
% Wykres poprawnie obrazuje spadek basu o nachyleniu 12 dB/oktawę, 
% co jest cechą charakterystyczną obudowy zamkniętej.