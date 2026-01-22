% bs_spektrogramm.m: Spektrogramm eines Biosignals
% Funktionen:
% * Import einer hdf5-Datei vom g.USBamp
% * grafische Übersicht über gesamten Datensatz, weiter mit Tastendruck
% * Separation eines Kanals -> Vektor x
% * Zuschneiden von x auf das gewünschte Analysefenster
% * Parametrierung, Berechnung und Darstellung des Spektrogramms des
%   Signals im Analysefenster
% Variablen:
% x : Biosignal im gewünschten Zeitfenster
% SG: Spektrogramm
% Programmsteuerung:
% -> über Variablen nach Programmkopf
%___________________________________________________
% Autoren: Matthias Laukner,  
% letzte Änderung: 21.12.21
% Version: 0.2
%___________________________________________________

clear all; clf; % aller Variablen löschen, Grafik löschen

% Eingaben:
Kanal = 1;      % zu separierender Kanal
t_FFT = 1;    % Breite des FFT-Fensters in s
Blockabtastintervall = 0.1;    % Blockabtastintervall in s
Analysefenster = [0 Inf]; % Analysefenster in s, Inf, wenn Analysefenster bis zum Dateiende gehen soll
%Analysefenster = [60 65]; % Analysefenster in s, Inf, wenn Analysefenster bis zum Dateiende gehen soll
f_Anzeige_Fenster = [0 Inf]; % Anzeigefenster für Amplitudengang in Hz
%f_Anzeige_Fenster = [0 50]; % Anzeigefenster für Amplitudengang in Hz
k_cmax = 1;        % rel. Anteil von SGB_max der der oberen Farbgrenze zugeordnet wird (Farbfensterung)
k_cmin = 0;       % rel. Anteil von SGB_max der der unteren Farbgrenze zugeordnet wird (Farbfensterung)


%_______________________________________________________

t_Overlap = t_FFT - Blockabtastintervall;       % Überlappung der FFT-Fenster in s

[t,M,Marker_Time,Marker_Text] = import_hdf5;  % hdf5-Datei laden und Daten separieren

if ~isempty(Marker_Time)
    Marker_verwendet = 1;   % 1: Marker werden gezeichnet
else
    Marker_verwendet = 0;   % 0: Marker werden nicht gezeichnet
end


T = t(2) - t(1);         % Abtastzeit
fs = 1/T;                % Abtastfrequenz
N = length(t);           % Anzahl Abtastwerte Datensatz 

N_FFT = round(t_FFT/T);             % FFT-Größe
N_Overlap = round(t_Overlap/T);     % diskrete Überlappungszeit
if Analysefenster(2) == inf
    Analysefenster(2) = (N-1)*T;          % obere Fenstergrenze: Vektorende
end
Nu_AF = round(Analysefenster(1)/T)+1; % diskrete untere Fenstergrenze
No_AF = round(Analysefenster(2)/T)+1; % diskrete obere Fenstergrenze

FensterUeberlappung = N_Overlap/N_FFT*100;  % Fensterüberlappung in Prozent
disp(['Fensterüberlappung: ' num2str(FensterUeberlappung) ' %']);

x_gesamt = M(:,Kanal);               % Geamtsignal des gewünschten Kanals separieren
t_gesamt = t;                        % Zeitvektor des Gesamtsignals

% Signal auf Analysefenster begrenzen

x = x_gesamt(Nu_AF:No_AF);           % Signal im Analysefenster
t = t(Nu_AF:No_AF);                  % Zeitvektor im Analysefenster

if f_Anzeige_Fenster(2) == Inf
    f_Anzeige_Fenster(2) = fs/2; % Darstellung bis zur halben Abtastfrequenz
end


clf;                                 % Grafik löschen
% grafische Darstellung

ah(1) = subplot(2,1,1);            % obere Spur: Zeitfunktion
plot(t,x);               % Zeitfunktion im Analysefenster plotten
                         %(damit interessante Zeitausschnitte im Gesamtsignal gesucht werden können)
xlim(Analysefenster);    % x-Limits gemäß Analysefenster                        
xlabel('t in s');        % x-Achse beschriften
ylabel('x');             % y-Achse beschriften
title(['Biosignal']); %   Titel
grid on;

% Marker einzeichnen (wenn verwendet) und beschriften:
if Marker_verwendet
    txt = text(t_gesamt(Marker_Time),M(Marker_Time,Kanal),Marker_Text); % Vektor mit Handles der Text-Objekte
    set(txt,'Rotation',90);                          % Markerbeschriftungen 90° gegen Uhrzeigersinn drehen
    set(txt,'FontSize',8);       % Größe der Markertexte
end;

ah(2) = subplot(2,1,2); % untere Spur: Spektrogramm des gewählten Zeitausschnittes

[SG,f,tm] = spectrogram(x,N_FFT,N_Overlap,N_FFT,fs); % Spektrogramm des gewünschten Zeitausschnittes berechnen
% f: Vektor mit Frequenzen
% tm: Vektor mit Fenstermittenzeitpunkten
% SG: Spektrogramm des gewünschten Zeitausschnittes

tm = tm + Analysefenster(1);  % Fenstermittenzeitpunkte bezüglich Gesamtvektor berechnen

tm_Grenzen = [tm(1) tm(end)]; % Vektor mit Fenstergrenzen bezüglich Analysezeit

SGB = 2*abs(SG)/N_FFT;   % Betrag des Spektrogramms in V berechnen
SGB_min = min(min(SGB)); % minimaler Betrag des Spektrogramms
SGB_max = max(max(SGB)); % maximaler Betrag des Spektrogramms

ah(2) = subplot(2,1,2); % untere Spur: Spektrogramm
colormap('jet');        % Colormap Regenbogenfarben
ih = image(tm_Grenzen,[f(1) f(end)],SGB);  % Spektrogramm als Bild ausgeben
set(ih,'CDataMapping','scaled');       % skaliertes Mapping der Farbdaten
caxis([k_cmin*SGB_max k_cmax*SGB_max]); % Farbfensterung anwenden
set(ah(2),'YDir','normal');             % y-Werte von unten nach oben ansteigend
ylim(f_Anzeige_Fenster);                % Fensterung der Frequenzbereichs

xlabel('t in s');  % x-Achse beschriften
ylabel('f in Hz'); % y-Achse beschriften
title(['Betrag des Spektrogramms']); % Titel
grid on;

linkaxes(ah,'x');     % in allen Graphen stets den gleichen Zeitausschnitt zoomen
xlim([t(1) t(end)]);  % Zeitfensterung auf Zeitausschnitt für den Spektrogramm berechnet wurde
c_Bar = colorbar;     % Farbbalken mit Zuordnung Spannungswerte-Farben
cb_pos = get(c_Bar,'Position');
cb_pos(1) = 0.92;      
set(c_Bar,'Position',cb_pos); % Farbbalken etwas weiter nach rechts als Standardposition schieben
c_Bar.Label.String = 'abs(SG)'; % Einheit zum Farbbalken angeben
