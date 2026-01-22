function [t,M,Marker_Time,Marker_Text] = import_hdf5

% Einlesen einer hdf5-Datei des g.USBamp
% Schritte:
% * Auslesen der Datenmatrix
% * Auslesen der Abtastfrequenz
% * grafische Darstellung aller Kanäle ab Wunschzeitpunkt
% * Auslesen (falls vorhanden) der Markerinformationen aus der Gruppe AsynchronData
%   (Marker- -zeit, -typ, und -bezeichnung)
%________________________________________________________
% wichtige Variablen:
% M: Datenmatrix, jeder Spaltenvektor enthält die Abtastwerte eines Kanals in V
% t: Vektor mit Abtastzeitpunkten in s
% Marker_Time : Vektor mit diskreten Zeitpunkten der Marker
% Marker_Text : Cell-Array mit Markertexten
% Marker_verwendet: 0: keine Marker verwendet, 1: Marker verwendet
% (Diese Variablen werden in eine *.mat-Datei gespeichert)
%________________________________________________________
% Autoren: Matthias Laukner, 
% letzte Änderung: 12.1.24
% Version: 0.4
%_________________________________________________________


clear all; clf;  % alle Variablen löschen, alle Grafiken löschen

% Parameter
t_Start_Anzeige = 3;   % grafische Anzeige ab t_Start_Anzeige s zur Ausblendung des Einschwingvorgangs
Marker_Text_Fontsize = 8;  % Punktgröße der Markerbeschriftung
save_mat_data = 0;     % Daten im *.mat-Format abspeichern (0/1)
%__________________________________________________________________________

U_LSB = 0.5/2^24;       % Werteauflösung in V
U_Einheit = 1E-06;      % Abtastwerte repräsentieren Spannungen in uV
Marker_Time = [];
Marker_Text = [];

% vollständigen hdf5-Dateinamen laden
[DateiName, PfadName] = uigetfile('*.hdf5', 'Bitte eine *.hdf5-Datei auswählen...');

if DateiName == 0
    disp('kein gültiger Dateiname ...');
    return
end;

DateiName_voll = [PfadName DateiName]; % vollen Dateinamen (inklusive Pfad) bilden

Group = 'RawData';      % Daten und Geräteparameter befinden sich in Gruppe 'RawData'
%h5disp(DateiName_voll);      % Datenstruktur anzeigen, bei Bedarf
info = h5info(DateiName_voll); % Datenstruktur in Variable info speichern, info enthält allerdings nicht die Abtastwerte

DatenMatrix = h5read(DateiName_voll,['/' Group '/' 'Samples']); % Daten und Geräteparameter befinden sich
                                                           % in Untergruppe 'Samples'
M = DatenMatrix'*U_Einheit;         % Umrechnung Spannungswerte in Volt sowie
                                    % Repräsentation der Kanäle als Spaltenvektoren
M = double(M);                      % Datenmatrix ins double-Format umwandeln

AcquisitionTaskDescription = h5read(DateiName_voll,['/' Group '/' 'AcquisitionTaskDescription']); 
ATD = AcquisitionTaskDescription{1};  % Die Zeichenkette ATD enthält Geräteparameter, insbesondere die Abtastfrequenz

% Abtastfrequenz bestimmen
Schluesselwort1 = '<SamplingFrequency>'; % Der gewünschte Parameter befindet sich immer zwischen 2 Schlüsselworten
Schluesselwort2 = ['</' Schluesselwort1(2:end)]; % hier <SamplingFrequency> und </SamplingFrequency>
Pos1_fs = findstr(ATD,Schluesselwort1); % Positionen der Schlüsselwörter im String finden
Pos2_fs = findstr(ATD,Schluesselwort2);
fs_String = ATD((Pos1_fs + length(Schluesselwort1)):(Pos2_fs - 1)); % fs-String aus ATD isolieren
fs = str2num(fs_String);  % fs_String in einen numerischen Wert umwandeln
T = 1/fs;                 % Abtastzeit

AnzKanaele = size(M,2);   % Anzahl Kanäle bestimmen
N          = size(M,1);   % Anzahl Abtastwerte eines Kanals
t = (0:(N-1))'*T;          % Zeitvektor
N_Start_Anzeige = round(t_Start_Anzeige/T)+1;  % diskrete Startzeit

for i = 1:AnzKanaele % Signale aller Kanäle grafisch darstellen ab t_Start_Anzeige
    ah(i) = subplot(AnzKanaele,1,i); % i-ten Subplot adressieren
    plot(t(N_Start_Anzeige:end),M(N_Start_Anzeige:end,i)); % i-tes Signal ab t_Start_Anzeige plotten
    xlabel('t in s'); % x-Achse beschriften
    ylabel('u in V'); % y-Achse beschriften
    title(['Kanal ' num2str(i)]); % Titel: Kanal mit Nummer
    grid on; % Gitterlinien einschalten
end;

linkaxes(ah,'x');  % in allen Graphen stets den gleichen Zeitausschnitt zoomen
xlim(ah(1),[t_Start_Anzeige t(end)]);  % darzustellender x-Achsen-Ausschnitt


% Bestimmen, ob Marker verwendet wurden
Group = 'AsynchronData';  % Gruppe AsynchronData enthält Marker-Information
AsynchronSignalTypes = h5read(DateiName_voll,['/' Group '/' 'AsynchronSignalTypes' ]); % Information auslesen
AST = AsynchronSignalTypes{1};  % String enthält alle Infos über Markertypen und Markerbezeichnungen

AsynchronData_info = info.Groups(1);  % Infostruktur über asynchrone Daten
AsynchronData_Datasets_info = AsynchronData_info.Datasets; % Infostruktur über Datensätze

Anz_Datasets_in_AsD = size(AsynchronData_Datasets_info,1);

% AST muss mindestens einmal das Schlüsselwert <AsynchronSignalDescription>  enthalten
% weiterhin muss die Gruppe AsynchronData mindestens 2 Datensätze enthalten
% neben dem Datensatz 'AsynchronSignalTypes' noch die Datensätze 'Time', 'TypeID etc.
% sonst wurden keine Marker verwendet

pos_ASD = findstr(AST,'<AsynchronSignalDescription>'); % Positionen der Schlüsselwörter im String finden
Marker_verwendet = ~isempty(pos_ASD) & Anz_Datasets_in_AsD > 1; % 1 wenn Marker verwendet wurden, sonst 0

% Marker (wenn verwendet) finden und in Grafik einzeichnen und beschriften:

%Marker_verwendet = 0;

if Marker_verwendet

    % Markerinformationen extrahieren:
    Marker_Time = h5read(DateiName_voll,['/' Group '/' 'Time']); % diskrete Zeitpunkte der Marker (in Abtastschritten)
    Anz_Marker = length(Marker_Time); % Anzahl gesetzter Marker
    Marker_TypeID = h5read(DateiName_voll,['/' Group '/' 'TypeID']); % Kenn-Nummer des n-ten Markers
    Marker_Value = h5read(DateiName_voll,['/' Group '/' 'Value']); % 1 entsp. ein, 0 entspr. aus

    % Markerbezeichnungen auslesen:
    Schluesselwort1 = '<Description>'; % Die gewünschte Markerbezeichnung befindet sich immer zwischen 2 Schlüsselworten
    Schluesselwort2 = ['</' Schluesselwort1(2:end)]; % hier <Description> und </Description>
    Pos1_SW = findstr(AST,Schluesselwort1); % Positionen der Schlüsselwörter im String finden
    Pos2_SW = findstr(AST,Schluesselwort2);
    Schluesselwort3 = '<ID>';          % ID der entsprechenden Markerbezeichnung
    Schluesselwort4 = ['</' Schluesselwort3(2:end)];
    Pos_SW3 = findstr(AST,Schluesselwort3);
    Pos_SW4 = findstr(AST,Schluesselwort4);

    Anz_Marker_Bezeichnungen = length(Pos1_SW);  % Anzahl verschiedener Markerbezeichnungen

    for i = 1:Anz_Marker_Bezeichnungen
        Marker_Bezeichnung{i} = AST((Pos1_SW(i) + length(Schluesselwort1)):(Pos2_SW(i) - 1)); % Markerbezeichnungen auslesen
        Marker_Bezeichnung_ID(i) = str2num(AST((Pos_SW3(i) + length(Schluesselwort3)):(Pos_SW4(i) - 1))); % zugehörige ID´s auslesen
        Marker_Bezeichnung_Nummer(Marker_Bezeichnung_ID(i)+1) = i;
    end;

    % Marker in Grafik einzeichnen:

    for i = 1:AnzKanaele % Marker in alle Kanäle einzeichnen 
        subplot(AnzKanaele,1,i); % i-ten Subplot adressieren
        hold on;
        plot(t(Marker_Time),M(Marker_Time,i),'r*'); % Marker einzeichnen
        for j = 1:Anz_Marker
            % Cell-Array mit Markertexten bilden
            Marker_Text{j} = Marker_Bezeichnung{Marker_Bezeichnung_Nummer(Marker_TypeID(j)+1)};
            if Marker_Value(j) == 0 % Erkennung Ende Anfang-Ende-Markers
                Marker_Text{j} = [Marker_Text{j} ' Ende']; % Bei Anfang-Ende-Marker Ende beschriften
            end;
            txt(j) = text(t(Marker_Time(j)),M(Marker_Time(j),i),Marker_Text{j}); % Handle des aktuellen Text-Objektes
            set(txt(j),'Rotation',90); % Text 90° gegen Uhrzeigersinn drehen
        end;
        
        set(txt,'FontSize',Marker_Text_Fontsize); % Größe des Markertextes einstellen

    end;

end;

% Datenmatrix, Zeitvektor und Markerinformationen im *.mat-Format
% speichern, wenn gewünscht

if save_mat_data
    if Marker_verwendet
        save([DateiName_voll(1:(end-5)) '.mat'],'M','t','Marker_Time','Marker_Text','Marker_verwendet');
    else
        save([DateiName_voll(1:(end-5)) '.mat'],'M','t','Marker_verwendet');
    end
end






