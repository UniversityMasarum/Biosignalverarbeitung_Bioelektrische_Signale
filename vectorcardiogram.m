% vectorcardiogram.m: Berechnung und Darstellung des 2D-Vektorkardiogramms
% und aller 6 Standardableitungen aus Einthoven-Ableitungen I und II
%
% Funktionen:
% * Laden der EKG-Daten aus Einthoven-Ableitungen I und II
% * Berechnung des 2D-Vektorkardiogramms (VCG) in der Frontalebene
% * Berechnung aller 6 Standardableitungen aus den Einthoven-Ableitungen
% * Grafische Darstellung des VCG und aller 6 Ableitungen
%
% Variablen:
% I, II: Einthoven-Ableitungen I und II
% VCG: 2D-Vektorkardiogramm (X-Y-Projektion in der Frontalebene)
% aVR, aVL, aVF: Augmented Voltage - Ableitungen
% III: Ableitung III (abgeleitet aus I und II)
%___________________________________________________
% Autoren: [Ihr Name]
% Datum: 22.01.2026
% Version: 1.0
%___________________________________________________

clear all; clf;

% Parameter
t_Start_Anzeige = 0;      % Startzeit für Anzeige in s
show_vcg_only = 0;        % 1: nur VCG anzeigen, 0: auch Standard-Ableitungen
segment_length = 2;       % Segmentlänge für VCG-Darstellung in s (0 = gesamtes Signal)

%_______________________________________________________

% Laden der EKG-Daten
disp('Bitte die Datei EKG_Einthoven_I_II.mat auswählen...');
[FileName, PathName] = uigetfile('*.mat', 'Bitte EKG-Datei auswählen...');

if FileName == 0
    disp('Keine Datei ausgewählt.');
    return;
end

DateiName_voll = [PathName FileName];
load(DateiName_voll);  % Lädt t, I, II und ggf. weitere Variablen

% Falls Daten nicht als t, I, II vorhanden sind, versuchen alternative Namen
if ~exist('t', 'var')
    disp('Warnung: Zeitvektor "t" nicht gefunden.');
    N = length(I);
    if exist('fs', 'var')
        t = (0:N-1)/fs;
    else
        t = (0:N-1)/1000;  % Annahme: 1000 Hz
    end
end

% Abtastfrequenz bestimmen
if length(t) > 1
    T = t(2) - t(1);
    fs = 1/T;
else
    fs = 1000;
    T = 1/fs;
    t = (0:length(I)-1)*T;
end

N = length(I);

% Überprüfung der Daten
if length(I) ~= length(II)
    disp('Fehler: Länge von Ableitung I und II stimmt nicht überein.');
    return;
end

disp(['Datei geladen: ' FileName]);
disp(['Abtastfrequenz: ' num2str(fs) ' Hz']);
disp(['Anzahl Abtastwerte: ' num2str(N)]);
disp(['Signaldauer: ' num2str(t(end)) ' s']);

%% Berechnung aller 6 Standardableitungen aus Einthoven-Ableitungen I und II

% Ableitung III (nach Einthoven: III = II - I)
III = II - I;

% Berechnung des äquivalenten bipolaren Signals (als Vektor)
% Einthoven-Dreieck: I zeigt zu 0°, II zeigt zu 60°
% Dies entspricht einem räumlichen System

% Augmented Voltage Ableitungen (normalisiert)
% aVR: verstärkte Ableitung gegen rechts (Winkel 210°)
% aVL: verstärkte Ableitung gegen links (Winkel 330° oder -30°)
% aVF: verstärkte Ableitung gegen Fuß (Winkel 90°)

% Die augmented voltage Ableitungen werden aus I, II und III berechnet:
aVR = -(I + II) / 2;
aVL = (I - III) / 2;
aVF = (II + III) / 2;

%% 2D-Vektorkardiogramm (VCG) in der Frontalebene

% Das VCG wird durch die X- und Y-Komponenten dargestellt
% Basierend auf dem Einthoven-Dreieck:
% X-Komponente: Ableitung I (direkt von links nach rechts)
% Y-Komponente: (Ableitung II - I/2) oder äquivalent zwei Drittel von II minus ein Drittel von I

% Normalisierte X- und Y-Komponenten:
VCG_X = I;                    % X-Komponente (links-rechts)
VCG_Y = (2*II - I) / sqrt(3); % Y-Komponente (inferior-superior), normalisiert

%% Grafische Darstellung

% Bestimmung des Anzeigebereichs
N_Start = max(1, round(t_Start_Anzeige * fs) + 1);
N_End = N;

if segment_length > 0
    N_End = min(N, round((t_Start_Anzeige + segment_length) * fs) + 1);
end

t_display = t(N_Start:N_End);
I_display = I(N_Start:N_End);
II_display = II(N_Start:N_End);
III_display = III(N_Start:N_End);
aVR_display = aVR(N_Start:N_End);
aVL_display = aVL(N_Start:N_End);
aVF_display = aVF(N_Start:N_End);
VCG_X_display = VCG_X(N_Start:N_End);
VCG_Y_display = VCG_Y(N_Start:N_End);

fig1 = figure('Name', 'Vektorkardiogramm und Standardableitungen', 'NumberTitle', 'off');
set(fig1, 'Position', [100 100 1400 900]);

% 2D-Vektorkardiogramm (obere Grafik)
ah(1) = subplot(3,3,1);
plot(VCG_X_display, VCG_Y_display, 'b-', 'LineWidth', 1.5);
hold on;
plot(VCG_X_display(1), VCG_Y_display(1), 'go', 'MarkerSize', 8, 'MarkerFaceColor', 'g'); % Start
plot(VCG_X_display(end), VCG_Y_display(end), 'r*', 'MarkerSize', 12);  % Ende
grid on;
xlabel('VCG_X (Ableitung I) in mV');
ylabel('VCG_Y in mV');
title('2D-Vektorkardiogramm (Frontalebene)');
axis equal;
legend('VCG-Kurve', 'Start', 'Ende');

% Bipolaren Ableitungen (Einthoven)
ah(2) = subplot(3,3,2);
plot(t_display, I_display, 'b-', 'LineWidth', 1);
xlabel('t in s');
ylabel('Spannung in mV');
title('Ableitung I');
grid on;

ah(3) = subplot(3,3,3);
plot(t_display, II_display, 'r-', 'LineWidth', 1);
xlabel('t in s');
ylabel('Spannung in mV');
title('Ableitung II');
grid on;

ah(4) = subplot(3,3,4);
plot(t_display, III_display, 'g-', 'LineWidth', 1);
xlabel('t in s');
ylabel('Spannung in mV');
title('Ableitung III (= II - I)');
grid on;

% Augmented Voltage Ableitungen
ah(5) = subplot(3,3,5);
plot(t_display, aVR_display, 'm-', 'LineWidth', 1);
xlabel('t in s');
ylabel('Spannung in mV');
title('Ableitung aVR');
grid on;

ah(6) = subplot(3,3,6);
plot(t_display, aVL_display, 'c-', 'LineWidth', 1);
xlabel('t in s');
ylabel('Spannung in mV');
title('Ableitung aVL');
grid on;

ah(7) = subplot(3,3,7);
plot(t_display, aVF_display, 'k-', 'LineWidth', 1);
xlabel('t in s');
ylabel('Spannung in mV');
title('Ableitung aVF');
grid on;

% VCG-Komponenten zeitlich
ah(8) = subplot(3,3,8);
plot(t_display, VCG_X_display, 'b-', 'LineWidth', 1);
hold on;
plot(t_display, VCG_Y_display, 'r-', 'LineWidth', 1);
xlabel('t in s');
ylabel('Spannung in mV');
title('VCG-Komponenten (X und Y)');
legend('VCG_X', 'VCG_Y');
grid on;

% Magnitude des VCG
VCG_Magnitude = sqrt(VCG_X.^2 + VCG_Y.^2);
VCG_Mag_display = VCG_Magnitude(N_Start:N_End);
ah(9) = subplot(3,3,9);
plot(t_display, VCG_Mag_display, 'Color', [0.8 0.2 0.8], 'LineWidth', 1);
xlabel('t in s');
ylabel('Magnitude in mV');
title('VCG-Magnitude');
grid on;

% Synchronisierung der x-Achsen für Zeitdiagramme
linkaxes(ah(2:7), 'x');
xlim([t_display(1) t_display(end)]);

% Zusätzliche Information ausgeben
disp(' ');
disp('===== Zusammenfassung der Ableitungen =====');
disp('Bipolaren Ableitungen (Einthoven):');
disp(['  Ableitung I: min=' num2str(min(I_display), '%.3f') ' mV, max=' num2str(max(I_display), '%.3f') ' mV']);
disp(['  Ableitung II: min=' num2str(min(II_display), '%.3f') ' mV, max=' num2str(max(II_display), '%.3f') ' mV']);
disp(['  Ableitung III: min=' num2str(min(III_display), '%.3f') ' mV, max=' num2str(max(III_display), '%.3f') ' mV']);
disp('Augmented Voltage Ableitungen:');
disp(['  Ableitung aVR: min=' num2str(min(aVR_display), '%.3f') ' mV, max=' num2str(max(aVR_display), '%.3f') ' mV']);
disp(['  Ableitung aVL: min=' num2str(min(aVL_display), '%.3f') ' mV, max=' num2str(max(aVL_display), '%.3f') ' mV']);
disp(['  Ableitung aVF: min=' num2str(min(aVF_display), '%.3f') ' mV, max=' num2str(max(aVF_display), '%.3f') ' mV']);
disp('VCG-Analyse:');
disp(['  VCG_X: min=' num2str(min(VCG_X_display), '%.3f') ' mV, max=' num2str(max(VCG_X_display), '%.3f') ' mV']);
disp(['  VCG_Y: min=' num2str(min(VCG_Y_display), '%.3f') ' mV, max=' num2str(max(VCG_Y_display), '%.3f') ' mV']);
disp(['  VCG-Magnitude: min=' num2str(min(VCG_Mag_display), '%.3f') ' mV, max=' num2str(max(VCG_Mag_display), '%.3f') ' mV']);
disp(' ');
