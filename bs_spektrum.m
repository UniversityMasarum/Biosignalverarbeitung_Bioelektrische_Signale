% bs_spektrum.m: Berechnung und Darstellung des DFT-amplitudenspektrums eines Biosignals
% Funktionen:
% * Import einer hdf5-Datei vom g.USBamp
% * grafische Übersicht über gesamten Datensatz, weiter mit Tastendruck
% * Separation eines Kanals -> Vektor x
% * Zuschneiden von x auf das gewünschte Analysefenster
% * Parametrierung, Berechnung und Darstellung des DFT-Spektrums des
%   Signals im Analysefenster
% Variablen:
% x : Biosignal im gewünschten Zeitfenster
% X : DFT-Spektrum
% Programmsteuerung:
% -> über Variablen nach Programmkopf
%___________________________________________________
% Autoren: Matthias Laukner,  
% letzte Änderung: 20.12.21
% Version: 0.1
%___________________________________________________

clear all; clf; % aller Variablen löschen, Grafik löschen

% Eingaben:
Kanal = 1;      % zu separierender Kanal
Analysefenster = [0 Inf]; % Analysefenster in s, Inf, wenn Analysefenster bis zum Dateiende gehen soll
%Analysefenster = [1 80]; % Analysefenster in s, Inf, wenn Analysefenster bis zum Dateiende gehen soll
f_Anzeige_Fenster = [0 Inf]; % Anzeigefenster für Amplitudengang in Hz, Inf, wenn Anzeigefenster bis zum Dateiende gehen soll
%f_Anzeige_Fenster = [0 100]; % Anzeigefenster für Amplitudengang in Hz
LineWidth = 0.5;  % Linienstärke für Plots
%_______________________________________________________

[t,M,Marker_Time,Marker_Text] = import_hdf5;  % hdf5-Datei laden und Daten separieren

disp('Darstellung aller Signale des Datensatzes... ')
disp('Bitte Taste drücken ...');
pause;

if ~isempty(Marker_Time)
    Marker_verwendet = 1;   % 1: Marker werden gezeichnet
else
    Marker_verwendet = 0;   % 0: Marker werden nicht gezeichnet
end

T = t(2) - t(1);         % Abtastzeit
fs = 1/T;                % Abtastfrequenz
N = length(t);           % Anzahl Abtastwerte Datensatz 

if Analysefenster(2) == Inf
    Analysefenster(2) = (N-1)*T;          % obere Fenstergrenze: Signalende in s
end

Nu_AF = round(Analysefenster(1)/T)+1; % diskrete untere Fenstergrenze
No_AF = round(Analysefenster(2)/T)+1; % diskrete obere Fenstergrenze

x_gesamt = M(:,Kanal);               % Geamtsignal des gewünschten Kanals separieren
t_gesamt = t;                        % Zeitvektor des Gesamtsignals

% Signal auf Analysefenster begrenzen

x = x_gesamt(Nu_AF:No_AF);           % Signal im Analysefenster
t = t(Nu_AF:No_AF);                  % Zeitvektor im Analysefenster

N_FFT = length(t);                   % FFT-Größe: Fenstergröße

% DFT berechnen

fV = (0:N_FFT-1)*fs/N_FFT;   % Frequenzvektor
X = fft(x);                  % DFT
XBn = abs(X)*2/N_FFT;             % normiertes Amplitudenspektrum

% Grafik aufbauen:

% obere Spur: Zeitfunktion mit Markern darstellen

clf;                      % Grafik löschen
ah(1) = subplot(2,1,1);            % obere Spur: Zeitfunktion
plot(t,x);               % Zeitfunktion im Anzeigefenster plotten
                         %(damit interessante Zeitausschnitte im Gesamtsignal gesucht werden können)
xlabel('t in s');        % x-Achse beschriften
ylabel('x');        % y-Achse beschriften
title(['Biosignal']); %   Titel
grid on;
xlim(Analysefenster);    % x-Achsen-Limits auf Analysefenster beschränken


% Marker einzeichnen (wenn verwendet) und beschriften:
if Marker_verwendet
    txt = text(t_gesamt(Marker_Time),M(Marker_Time,Kanal),Marker_Text); % Vektor mit Handles der Text-Objekte
    set(txt,'Rotation',90);                          % Markerbeschriftungen 90° gegen Uhrzeigersinn drehen
    set(txt,'FontSize',8);       % Größe der Markertexte
end;



ah(2) = subplot(2,1,2); % untere Spur: FFT-amplitudenspektrum des gewählten Zeitausschnittes

st = stem(fV,XBn);       % Darstellung Betrag DFT (normiert)
set(st,'MarkerSize',1)
hold on;
grid on;
xlabel('f in Hz');
ylabel('|2*X/N|');
title('Amplitudenspektrum');

if f_Anzeige_Fenster(2) == Inf
    f_Anzeige_Fenster(2) = fs/2; % Darstellung bis zur halben Abtastfrequenz
end

linkaxes(ah,'off');

xlim(f_Anzeige_Fenster);

