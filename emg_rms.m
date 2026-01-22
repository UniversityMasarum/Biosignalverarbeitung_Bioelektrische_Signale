% emg_rms.m: Berechnung und Darstellung des Kurzzeit-Effektivwertes (RMS)
% eines EMG-Signals mit wählbarer Segmentgröße
%
% Funktionen:
% * Laden einer EMG-Datei im *.mat-Format
% * Berechnung des Kurzzeit-RMS (Root Mean Square) mit
%   wählbarer Segmentgröße
% * Grafische Darstellung des EMG-Signals und des RMS-Signals
% * Möglichkeit zur Darstellung verschiedener Segmentgrößen
%
% Variablen:
% emg: EMG-Rohsignal
% rms_sig: Kurzzeit-RMS-Signal
% segment_samples: Segmentgröße in Abtastwerten
%___________________________________________________
% Autoren: [Ihr Name]
% Datum: 22.01.2026
% Version: 1.0
%___________________________________________________

clear all; clf;

% Parameter
segment_length = 0.1;   % Segmentlänge für RMS-Berechnung in s
overlap_percent = 50;   % Überlappung der Segmente in Prozent (0-99)
display_filter = 0;     % 1: gefiltertes RMS anzeigen, 0: ungefiltert

%_______________________________________________________

% Laden der EMG-Daten
disp('Bitte die Datei emg.mat auswählen...');
[FileName, PathName] = uigetfile('*.mat', 'Bitte EMG-Datei auswählen...');

if FileName == 0
    disp('Keine Datei ausgewählt.');
    return;
end

DateiName_voll = [PathName FileName];
load(DateiName_voll);  % Lädt emg, t und/oder fs

% Überprüfung der geladenen Variablen und deren Namen
if ~exist('emg', 'var')
    % Versuchen, die erste numerische Variable zu finden
    vars = whos;
    for i = 1:length(vars)
        if isnumeric(vars(i).value) && ~strcmp(vars(i).name, 't') && ~strcmp(vars(i).name, 'fs')
            emg = eval(vars(i).name);
            disp(['EMG-Signal geladen aus Variable: ' vars(i).name]);
            break;
        end
    end
    
    if ~exist('emg', 'var')
        disp('Fehler: Keine EMG-Daten gefunden.');
        return;
    end
end

% Abtastfrequenz bestimmen
if ~exist('fs', 'var')
    if exist('t', 'var') && length(t) > 1
        T = t(2) - t(1);
        fs = 1/T;
    else
        % Standardannahme
        fs = 1000;
        disp('Warnung: Abtastfrequenz nicht gefunden. Annahme: 1000 Hz');
    end
end

% Zeitvektor erstellen (falls nicht vorhanden)
if ~exist('t', 'var')
    N = length(emg);
    T = 1/fs;
    t = (0:N-1)*T;
end

% EMG-Signal normalisieren (Spaltenvektor)
if size(emg, 2) > size(emg, 1)
    emg = emg';
end

N = length(emg);
T = 1/fs;

disp(['Datei geladen: ' FileName]);
disp(['Abtastfrequenz: ' num2str(fs) ' Hz']);
disp(['Anzahl Abtastwerte: ' num2str(N)]);
disp(['Signaldauer: ' num2str(t(end)) ' s']);
disp(['RMS-Segment-Länge: ' num2str(segment_length) ' s']);

%% RMS-Berechnung mit wählbarer Segmentgröße

% Segmentgrößen in Abtastwerten berechnen
segment_samples = round(segment_length * fs);
overlap_samples = round(segment_samples * overlap_percent / 100);
step_samples = segment_samples - overlap_samples;

% Sicherheitsüberprüfung
if segment_samples > N
    segment_samples = N;
    overlap_samples = 0;
    step_samples = N;
    disp('Warnung: Segmentlänge größer als Signal. Verwende gesamtes Signal.');
end

if step_samples < 1
    step_samples = 1;
end

% Berechnung des RMS-Signals mit Segmentierung
rms_indices = [];
rms_sig = [];

for start_idx = 1:step_samples:N-segment_samples+1
    end_idx = start_idx + segment_samples - 1;
    
    % RMS eines Segments berechnen
    segment = emg(start_idx:end_idx);
    rms_value = sqrt(mean(segment.^2));
    
    % Mittenzeitpunkt des Segments
    mid_idx = start_idx + round(segment_samples/2) - 1;
    
    rms_sig = [rms_sig; rms_value];
    rms_indices = [rms_indices; mid_idx];
end

% Zeitvektor für RMS-Werte
t_rms = t(rms_indices);

% Optional: Glätten des RMS-Signals mit beweglichem Durchschnitt
if display_filter
    filter_length = max(3, round(segment_samples/2));
    rms_sig_filtered = movmean(rms_sig, filter_length);
else
    rms_sig_filtered = rms_sig;
end

% Statistische Auswertung
emg_rms_total = sqrt(mean(emg.^2));  % Gesamt-RMS
emg_max = max(abs(emg));
emg_mean = mean(emg);
emg_std = std(emg);

rms_mean = mean(rms_sig);
rms_max = max(rms_sig);
rms_min = min(rms_sig);
rms_std = std(rms_sig);

%% Grafische Darstellung

fig = figure('Name', 'EMG RMS-Analyse', 'NumberTitle', 'off');
set(fig, 'Position', [100 100 1400 800]);

% 1. EMG-Signal mit RMS überlagert
ah(1) = subplot(3,1,1);
plot(t, emg, 'b-', 'LineWidth', 0.5);
hold on;
if display_filter
    plot(t_rms, rms_sig_filtered, 'r-', 'LineWidth', 2, 'DisplayName', 'RMS (gefiltert)');
else
    plot(t_rms, rms_sig, 'r-', 'LineWidth', 2, 'DisplayName', 'RMS');
end
plot(t_rms, -rms_sig_filtered, 'r-', 'LineWidth', 2, 'HandleVisibility', 'off');  % Symmetrisches Band
xlabel('Zeit in s');
ylabel('Spannung in mV');
title(['EMG-Signal mit Kurzzeit-RMS (Segmentlänge: ' num2str(segment_length*1000) ' ms)']);
grid on;
legend('EMG', 'RMS');

% 2. RMS-Signal zeitlich
ah(2) = subplot(3,1,2);
plot(t_rms, rms_sig, 'b-', 'LineWidth', 1.5, 'DisplayName', 'RMS');
hold on;
if display_filter
    plot(t_rms, rms_sig_filtered, 'r--', 'LineWidth', 2, 'DisplayName', 'RMS (gefiltert)');
end
plot(t_rms, rms_mean*ones(size(t_rms)), 'k--', 'LineWidth', 1, 'DisplayName', ['Mittelwert: ' num2str(rms_mean, '%.4f')]);
xlabel('Zeit in s');
ylabel('RMS in mV');
title('Kurzzeit-RMS-Werte');
grid on;
legend('RMS', 'RMS gefiltert', 'Mittelwert');

% 3. Histogram der RMS-Verteilung
ah(3) = subplot(3,1,3);
histogram(rms_sig, 30, 'FaceColor', [0.2 0.6 1], 'EdgeColor', 'black');
hold on;
xline(rms_mean, 'r--', 'LineWidth', 2, 'DisplayName', ['Mittel: ' num2str(rms_mean, '%.4f')]);
xline(rms_median, 'g--', 'LineWidth', 2, 'DisplayName', ['Median: ' num2str(rms_median, '%.4f')]);
xlabel('RMS in mV');
ylabel('Anzahl');
title('Histogramm der RMS-Verteilung');
grid on;
legend('RMS-Verteilung', 'Mittelwert', 'Median');

%% Möglichkeit zur Vergleich verschiedener Segmentgrößen

fig2 = figure('Name', 'Vergleich verschiedener Segmentgrößen', 'NumberTitle', 'off');
set(fig2, 'Position', [100 100 1400 600]);

segment_lengths_to_compare = [0.05, 0.1, 0.2, 0.5];  % in Sekunden
colors = {'b', 'r', 'g', 'm'};

for seg_idx = 1:length(segment_lengths_to_compare)
    seg_len = segment_lengths_to_compare(seg_idx);
    seg_samples = round(seg_len * fs);
    
    if seg_samples > N
        continue;
    end
    
    overlap_samp = round(seg_samples * overlap_percent / 100);
    step_samp = seg_samples - overlap_samp;
    
    rms_temp = [];
    t_rms_temp = [];
    
    for start_idx = 1:step_samp:N-seg_samples+1
        end_idx = start_idx + seg_samples - 1;
        segment = emg(start_idx:end_idx);
        rms_value = sqrt(mean(segment.^2));
        mid_idx = start_idx + round(seg_samples/2) - 1;
        
        rms_temp = [rms_temp; rms_value];
        t_rms_temp = [t_rms_temp; t(mid_idx)];
    end
    
    plot(t_rms_temp, rms_temp, [colors{seg_idx} '-'], 'LineWidth', 1.5, ...
        'DisplayName', ['Segment: ' num2str(seg_len*1000) ' ms']);
    hold on;
end

xlabel('Zeit in s');
ylabel('RMS in mV');
title('Vergleich verschiedener RMS-Segmentgrößen');
grid on;
legend('Location', 'best');

%% Rechnergenerierte Median-Berechnung (falls nicht existiert)
if ~exist('rms_median', 'var')
    rms_median = median(rms_sig);
end

%% Konsolen-Ausgabe

disp(' ');
disp('===== EMG-Signaleigenschaften =====');
disp(['Rohsignal RMS: ' num2str(emg_rms_total, '%.4f') ' mV']);
disp(['Max. Amplitude: ' num2str(emg_max, '%.4f') ' mV']);
disp(['Mittelwert: ' num2str(emg_mean, '%.6f') ' mV']);
disp(['Standardabweichung: ' num2str(emg_std, '%.4f') ' mV']);
disp(' ');
disp('===== RMS-Analyse =====');
disp(['Segmentgröße: ' num2str(segment_length*1000) ' ms']);
disp(['Overlap: ' num2str(overlap_percent) ' %']);
disp(['Anzahl RMS-Werte: ' num2str(length(rms_sig))]);
disp(['RMS Mittelwert: ' num2str(rms_mean, '%.4f') ' mV']);
disp(['RMS Median: ' num2str(rms_median, '%.4f') ' mV']);
disp(['RMS Min: ' num2str(rms_min, '%.4f') ' mV']);
disp(['RMS Max: ' num2str(rms_max, '%.4f') ' mV']);
disp(['RMS Std Dev: ' num2str(rms_std, '%.4f') ' mV']);
disp(['RMS Range: ' num2str(rms_max - rms_min, '%.4f') ' mV']);
disp(' ');
