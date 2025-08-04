%****************************************************************
%
% nuint20 ("Numerische Integration, Version 20") :
%	Programm zur numerischen Integration von Satellitenbahnen
% 	unter Beruecksichtigung des Gravitationspotentials der Erde
%
%****************************************************************
%
%			- Hauptprogramm -
%
%****************************************************************
%
% Stand			: 16.04.1999
% Autor			: Daniel Koenig
% letzte Aenderung	: 16.04.1999
%
%****************************************************************
%	Bei Rechnungen alle Winkel in Bogenmass !
%****************************************************************


format long g

clear


%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>

%*******************************************
%
%	----- Vereinbarungsteil -----
%
%*******************************************


global RHO K MUE AMOD 
global MAXDEG CNMFN SNMFN CNMQN SNMQN
global VATN1M VBTN2M VATPN1 VCTM1


RHO = 180./pi;
K = 0;


%--------------------------------------------------------------
% Name der Eingabedatei (ein) mit den Anfangseinstellungen

%ein = 'eingabedatei_ISS.dat';
ein = 'eingabedatei_ISS.dat';
%------------------------


%-----------------------------------------------------------------------
% shcofn	: "spherical harmonics' cofficients, fully normalised"
%		  Name der Datei, welche die vollst. normierten
%		  Kugelfunktionskoeffizienten (KF-Koeff.) enthaelt

shcofn = 'C21.dat';
%------------------------


%------------------------------------------------------------------------
% Namen der Ausgabedateien fuer die geloesten Satellitenoerter
% (sl : "Satellite locations")
auskar = 'slcar113_601_0.dat';		% Satellitenoerter in kartes. Koord.
aussph = 'slsph113_601_0.dat';		% Satellitenoerter in sphaer. Koord.
auskep = 'slkep113_601_0.dat';		% Satellitenoerter in 
						%   oskulierenden Keplerelementen
%------------------------


%----------------------------------------------------------------
% Name der Datei fuer Kontrollausgabe waehrend der Integration :
% (Kontrolle, ob Prozess noch laeuft)
ktraus = 'ktraus113_601_0.tmp';
%------------------------------------------


%----------------------------------------------------------
% Kennziffer, mit der entschieden werden kann, ob nach
% Durchfuehrung der Integration die Schrittweiten waehrend
% der Integration und die Intervllaengen nach der
% Interpolation ausgegeben werden sollen (1:ja / 0:nein) :

ghav1 = 1;
%----------------


%----------------------------------------------------------
% Namen der Dateien mit den Plots :

% Plot mit Betraegen der Differenzvektoren zw. numer. berechneter Bahn
% und analyt. Vorgabe :  dovt45_*.eps
plstr1 = 'dovt113_601_0.eps';

% Plots mit Stoerungen in den Keplerelemente :
plstr2 = 'da113_601_0.eps';		%   Stoerung in a
plstr3 = 'de113_601_0.eps';		%   Stoerung in e
plstr4 = 'di113_601_0.eps';		%   Stoerung in i
plstr5 = 'dko113_601_0.eps';		%   Stoerung in KO
plstr6 = 'dgo113_601_0.eps';		%   Stoerung in GO
plstr7 = 'dm113_601_0.eps';		%   Stoerung in M

% Plot mit 3D-Trajektorien :
plstr14 = 'trj113_601_0.eps';

% Plots mit absoluten Werten der oskulierenden Keplerelemente :
plstr8 = 'oka113_601_0.eps';
plstr9 = 'oke113_601_0.eps';
plstr10 = 'oki113_601_0.eps';
plstr11 = 'okko113_601_0.eps';
plstr12 = 'okgo113_601_0.eps';
plstr13 = 'okgm113_601_0.eps';

plstr17 = 'analytische_Loesung.eps';
%--------------------------------------------------------------


%--------------------------------------------------------------
% Plot mit Intervallaengen waehrend der Integration
plstr15 = 'ivlwin113_601_0.eps';

% Plot mit Intervallaengen nach der Interpolation
plstr16 = 'ivlnip113_601_0.eps';
%--------------------------------------------------------------



%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
%OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>



%*******************************************
%
%	----- Einleseteil -----
%
%*******************************************

%------------------------------------------------------
% 1.) Einlesen der Anfangseinstellungen mit Hilfe der 
%     function "anfld" aus der Eingabedatei "ein"

anfes = anfld(ein);

%------------------------------------------------------
% Reihenfolge der Variablen in der Eingabedatei
% und ihre Bedeutung :
% (Rueckgabe im Vektor anfes : "Anfangseinstellungen")
%
% aweid		: Kennziffer fuer Art der Anfangswerte ("Anfangswerte-ID"):
%		  1: kartes. Koord. / 2: sphaer. Koord. / 3: Keplerelemente
%
% koosys	: Kennziffer koosys("Koordinatensystem") fuer 
%		  das Bezugssystem der Anfangswerte:
%		  1: Quasi-inertiales System(qiS) / 2: erdfestes System(efS)
%		Keplerelemente sind Koordinaten im qiS !
%		also :  aweid=3 => koosys=1 
%
% awor(i), i= 1,...,6	: 6 Original-Anfangswerte im Vektor "awor":
%		Einheiten:
%		  - Strecken	: Meter
%		  - Winkel	: festgelegt durch wieinh
%
% wieinh	: falls vorhanden (aweid= 2, 3),
%		  Einheit der Winkel der Original-Anfangswerte
%		  0: keine Winkel vorhanden / 1: [Altgrad]
%		  2: [Neugrad] / 3: [Bogenmass]
%
% MAXDEG	: max. Entwicklungsgrad der Kugelfunktionsentwicklung
%		  des Gravitationspotentials der Erde (globale Variable)
%
% intmid	: Kennziffer  fuer das Integrationsverfahren 
%		  ("Integrationsmethode-ID"):
%		  1: ode23 / 2: ode45 / 3: ode113
%
% t0		: Anfangszeitpunkt	[sec]
% tfinal	: Endzeitpunkt		[sec]
%
% eumrid	: Kennziffer, ob bestimmter Bruchteil an Erdumrundungen
%		  gewuenscht ist ("Erdumrundungs-ID")
%		  0: nein / 1: ja
%
% anzvu		: Anzahl an vollen Erdumrundungen
% 
% inpaid	: Kennziffer fuer Integrationsparameter
%		  ("Integr.parameter-ID"):
%  		  0: Toleranz wird nicht definiert
%		     (Standardwert wird verwendet),
%		  1: Toleranz wird definiert
%
% reltol	: relative Toleranz (fuer lokale Fehlerschranke l)
%
% abstol	: absolute Toleranz (fuer lokale Fehlerschranke l)
%
% stout		: Ausgabe statist. Daten des Integr.prozesses
%		  (0: nein / 1: ja)
%		  (Wert fuer 'Stats' in odeset)
%
% maxst		: max. Schrittweite ("max. stepsize")
%		  (Wert fuer 'MaxStep' in odeset)
%
% stpfak	: Faktor, der angibt, um das Wievielfache die Anzahl
%		  der automat. von Matlab gewaehlten Stuetzpunkte
%		  erhoeht werden soll (Wert fuer 'Refine' in odeset)
%
% intvid	: Kennziffer fuer Art der Integrationsintervalle der
%		  Ausgabe (Intervallaenge)
%		  1: automatisch von Matlab angepasst
%		  2: aequidistant nach Massgabe von ivlaus
%
% ivlaus	: Intervallaenge fuer Ausgabe [sec]
%
% Kennziffern fuer Ausgaben der versch. Koordinaten ("Ausgabe-ID"):
% 0: keine Ausgabe der betreffenden Koordinaten
% 1: Ausgabe
% ausid1	: kartes. Koord.
% ausid2	: sphaer. Koord.
% ausid3	: Keplerelemente
%------------------------------------------------------
% Uebergabe der eingelesenen Werte :
%------------------------------------

aweid = anfes(1);
koosys = anfes(2);

awor = zeros(6,1);
awor = anfes(3:8);

wieinh = anfes(9);

MAXDEG = anfes(10);
intmid = anfes(11);

t0 = anfes(12);
tfinal = anfes(13);
eumrid = anfes(14);
anzvu = anfes(15);

inpaid = anfes(16);
reltol = anfes(17);
abstol = anfes(18);
stout = anfes(19);
maxst = anfes(20);
stpfak = anfes(21);

intvid = anfes(22);
ivlaus = anfes(23);
ausid1 = anfes(24);
ausid2 = anfes(25);
ausid3 = anfes(26);
%------------------------------------

%==========================================================
% Alle AWe sind jetzt eingelesen und an die entsprechenden
% Variablen uebergeben worden
%==========================================================



disp('-----------------')
disp('Alle Anfangseinstellungen inkl. AWe sind jetzt eingelesen.')
disp('==== weiter mit nuint2 ====')
disp(' ')



%--------------------------------------------------------
% 2.) Einlesen der grossen Halbachse A,
%     der geozentr. Gravitationskonstante MUE
%     und der vollst. normierten KF-Koeffizienten
%
%     function : hkein2.m

disp('-----------------')
disp('Einlesen der KF-Koeff.')


t1 = clock;
%++++++++++++++++++++++++++++++++++++++++++++

azfnco = hkein2(shcofn);		% "Anzahl an fully normalised coeff."
					% gesamte Anzahl eingelesener Koeff.
					% (jeweils fuer Cnm und Snm)
%++++++++++++++++++++++++++++++++++++++++++++
t2 = clock;

dt = ( t2(6) + t2(5)*60 + t2(4)*3600 )...
    - ( t1(6) + t1(5)*60 + t1(4)*3600 );

disp( [ 'benoetigte Zeit dt zum Einlesen der harmon. Koeff. :  ' ...
        num2str(dt), ' sec' ]  )

disp( [ 'Anzahl azfnco an eingelesenen KF-Koeff. :  ' num2str(azfnco) ] )

disp('-----------------')
disp('==== weiter mit numint2 ====')
disp(' ')
%---------------------------------------------------------

%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>

% % % % % 
% % % % % 
% % % % % %analytische Lösung für C22
% % % % % %C22_overbar = CNMFN(6)
% % % % % %S22_overbar = SNMFN(6)
% % % % % 
% % % % % C22_overbar =  0.243815798120e-05
% % % % % S22_overbar = -0.139990174643e-05
% % % % % 
% % % % % C22 = sqrt(5/12)*C22_overbar
% % % % % S22 = sqrt(5/12)*S22_overbar
% % % % % a0 = awor(1)
% % % % % aE = AMOD
% % % % % e0 = awor(2)
% % % % % i0 = awor(3)/RHO
% % % % % mue = MUE
% % % % % nSAT = sqrt(mue/a0^3)
% % % % % wE   = 2*pi/(23*3600+56*60+4.091)
% % % % % w0 = awor(4)/RHO
% % % % % W0 = awor(5)/RHO
% % % % % 
% % % % % for t=0:10:86400
% % % % %     k=t/10 + 1;
% % % % %     epoche(k) = t;
% % % % % DaC22(k) = (3/2)*nSAT*a0*(aE/a0)^2 * C22 * (...
% % % % %     +(1 + cos(i0))^2 * cos( 2*( w0 + nSAT*t + W0 - wE*t)) /(nSAT - wE) ...
% % % % %     -(1 - cos(i0))^2 * cos( 2*(-w0 - nSAT*t + W0 - wE*t)) /(nSAT + wE) );
% % % % % end
% % % % %   subplot(1,2,1)
% % % % %   plot(epoche, DaC22,'r')
% % % % %   title( { 'da = da(C22) analytisch' } )
% % % % %   xlabel('Zeit [s]'), ylabel('[m]')
% % % % %   eval ( [ 'print -deps ' plstr17 ] )
% % % % %   
% % % % %  for t=0:10:86400
% % % % %     k=t/10 + 1;
% % % % %     epoche(k) = t;
% % % % % DaS22(k) = (3/2)*nSAT*a0*(aE/a0)^2 * S22 * (...
% % % % %     +(1 + cos(i0))^2 * sin( 2*( w0 + nSAT*t + W0 - wE*t)) /(nSAT - wE) ...
% % % % %     -(1 - cos(i0))^2 * sin( 2*(-w0 - nSAT*t + W0 - wE*t)) /(nSAT + wE) );
% % % % % end
% % % % %   subplot(1,2,2)
% % % % %   plot(epoche, DaS22,'r')
% % % % %   title( { 'da = da(S22) analytisch' } )
% % % % %   xlabel('Zeit [s]'), ylabel('[m]')
% % % % %   eval ( [ 'print -deps ' plstr17 ] )
% % % % %   
  
%*******************************************
%
%	----- Verarbeitungsteil -----
%
%*******************************************


%********************************
% 1.) Vorabberechnungen
%********************************

%-------------------------------------------------------
% 1.1) falls erforderlich (wieinh ~= 1), Umrechnung der Winkeleinheiten
%      in Bogenmass (rad) :

switch aweid

  case 2,			% sphaer. Koord.

    disp('-----------------')
    disp('Anfangswerte : sphaer. Koordinaten')
    switch wieinh
       case 1,
         disp('Altgrad -> Bogenmass')
	 awor(2:3) = awor(2:3) / RHO;
	 awor(5:6) = awor(5:6) / RHO;
       case 2,
         disp('Neugrad -> Bogenmass')
	 awor(2:3) = awor(2:3) *pi/200;
	 awor(5:6) = awor(5:6) *pi/200;
    end


  case 3,			% Keplerel.

    disp(' ')
    disp('-----------------')
    disp('Anfangswerte : Keplerelemente')
    switch wieinh
       case 1,
         disp('Altgrad -> Bogenmass')
	 awor(3:6) = awor(3:6) / RHO;
       case 2,
         disp('Neugrad -> Bogenmass')
	 awor(3:6) = awor(3:6) *pi/200;
    end

end
%--------------------------------------------------------


%----------------------------------------------------------------
% 1.2) Falls notwendig (aweid = 2, 3), Umrechnung der AWe in
%      kartes. Koordinaten: Vektor "awkt"

if aweid ~= 1
  disp(' ')
  disp('-----------------')
  disp('Umrechnung der Anfangswerte in kartes. Koordinaten')
  switch aweid
    case 2, mumr = 2;
    case 3, mumr = 4;
  end
  awkt = koumr(awor, mumr);	% AWe in kartes. Koord. 
				% (qiS oder efs)
else
  awkt = awor;

end
%----------------------------------------------------------------


%==========================================================
% Die AWe liegen jetzt in kartes. Koord. vor (Vektor awkt)
% (im qiS oder efS, je nach koosys)
%==========================================================


%----------------------------------------------------------------
% 1.3) Falls notwendig (koosys = 2), Umrechnung von awkt vom efS
%      ins qiS: Vektor "awktqi"

if koosys == 2
  disp(' ')
  disp('-----------------')
  disp('Umrechnung der AWe vom efS ins qiS')
  awktqi(1:3) = trqief(awor(1:3), 2, t0);	% Ort
  awktqi(4:6) = trqief(awor(4:6), 2, t0);	% Geschwindigkeit
						%   koosys = 2,  t = t0
else
  awktqi = awkt;

end
%----------------------------------------------------------------


%===================================================================
% Die AWe liegen jetzt in kartes. Koord. im qiS vor (Vektor awktqi)
%===================================================================


%-----------------------------------------------------------
% 1.4) Festlegung des Integrationsintervalls

%+++++++++++++++++
if eumrid == 1		% Abfrage, ob Anzahl der Erdumlaeufe festgelegt 
  disp(' ')
  disp('-----------------')
  disp('Integrationsintervall : Vielfaches (anzvu) der Umlaufperiode (per)')
  disp( [ 'anzvu =  ' num2str(anzvu) ] )

  awkep = zeros(6,1);

  if aweid ~= 3		% Umrechnung der AWe in Keplerelemente (awkep)
     awkep(1:6) = koumr(awktqi(1:6), 3);
  else
     awkep(1:6) = awor(1:6);
  end

  mwgs = sqrt( MUE / (awkep(1)^3) );	% mittl. Winkelgeschw.keit [rad/sec]
  per = 2*pi / mwgs;	% Periodendauer
  tfinal = anzvu * per;		% Ueberschreiben des eingelesenen Wertes
end


%+++++++++++++++++
if intvid == 2		% Abfrage, ob Intervallaengen aequidistant
			% mit Laenge ivlaus gewaehlt werden sollen
  disp('aequidistante Intervallaengen fuer Ausgabe')
  disp( [ '  Intervallaengen :  ' num2str(ivlaus) ' sec' ] )
  anziv = fix((tfinal - t0)/ ivlaus);	% Anzahl an Integrationsintervallen
  tspan = zeros(1, anziv + 2);

  tspan(1) = t0;
  for i1 = 1:1:anziv
    tspan(i1 + 1) = t0 + i1*ivlaus;
  end
  tspan(anziv + 2) = tfinal;

else
  disp('Intervallaengen =')
  disp('  automatisch bei der numer. Integration')
  disp('  von Matlab gewaehlte Schrittweiten')
  tspan =  [t0 tfinal];			% Integrationsintervall

end


ltsp = length(tspan);
disp( [ 'Integrationsintervall [sec] :  ', ...
        '[ ', num2str(tspan(1)), '  ',  num2str(tspan(ltsp)), ' ]' ] )

%-----------------------------------------------------------


%----------------------------------------------------------------
% 1.5) Umrechnung der vollst. normierten KF-Koeffizienten (CNMFN, SNMFN)
% in quasi-normierte (CNMQN, SNMQN)

disp(' ')
disp('-----------------')
disp('Umrechnung der vollst. normierten KF-Koeffizienten')
disp('   in quasi-normierte ...')

CNMQN = zeros(azfnco,1);
SNMQN = zeros(azfnco,1);
stelle = 0;

for n = 0:MAXDEG			% entspricht m = 0
    stelle = 0.5*n*(n+1);
    stelle = stelle + 1;
    hv1 = sqrt(n+n+1);
    CNMQN(stelle) = hv1*CNMFN(stelle);
    SNMQN(stelle) = hv1*SNMFN(stelle);

    hv1= sqrt(4*n + 2);

    for m = 1:n
        stelle = stelle + 1;
        CNMQN(stelle) = hv1*CNMFN(stelle);
        SNMQN(stelle) = hv1*SNMFN(stelle);
    end
end
%----------------------------------------------------------------


%-------------------------------------------------------------
% 1.6) Vorabberechnung der Vorfaktoren von a-tilde-(n+1)-m,
% b-tilde-(n+2)-m, a-tilde-punkt-(n+1)-m, c-tilde-(m+1)

disp(' ')
disp('-----------------')
disp('Vorabberechnung der Vorfaktoren von a-tilde-(n+1)-m, etc.')

VATN1M= zeros(azfnco,1);
VBTN2M= zeros(azfnco,1);
VATPN1= zeros(azfnco,1);
l= 0;

for n = 0:MAXDEG
    for m = 0:n
        stelle = 0.5*n*(n+1);
        l = l + 1;
        hv1 = sqrt((n+m+1)*(n-m+1));
        hv2 = sqrt((n+m+2)*(n-m+2));
        VATN1M(l) = -(n+n+1)/hv1;
        VBTN2M(l) = hv1/hv2;
        VATPN1(l) = -(n+n+1)/hv1;
    end
end


VCTM1 = zeros(MAXDEG + 1,1);

for m = 0:MAXDEG
    VCTM1(m + 1) = -sqrt((m+m+1)/(m+m+2));
end

%-------------------------------------------------------------


%-------------------------------------------------------------
% 1.7) Festlegen von Integrationsparametern,
% falls gewuenscht (tolid = 1)

if inpaid == 1
   disp(' ')
   disp('-----------------')
   disp('Festlegen von Integrationsparametern')
   atoxyz = zeros(6,1);
   atoxyz = [abstol; abstol; abstol; abstol; abstol; abstol];

   if stout == 1
     sthilf = 'on';
   end

   options = odeset('RelTol', reltol, 'AbsTol', atoxyz, ...
                    'Stats', sthilf, 'MaxStep', maxst, 'Refine', stpfak);

end

%-------------------------------------------------------------


%-------------------------------

%awor
%awkt
%awktqi

%disp('Enter druecken')
%pause
%disp('Es geht weiter ...')


disp(' ')
disp('-----------------')
%disp('[MAXDEG, AMOD, MUE] :')

disp( [ '[ MAXDEG, AMOD, MUE ] :  ', ...
        '[ ', num2str(MAXDEG),  ',  ',   num2str(AMOD), ' m,  ',  ...
        num2str(MUE), ' m^3/s^2 ]'  ] )


[MAXDEG, AMOD, MUE];


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')



disp('Integrationsparameter :')
disp( [ 'InPaID (0 : nein / 1 : ja) :  ' num2str(inpaid) ] )
options



disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')
%-------------------------------




%*****************************************************
%
% 2.) numer. Integration der Bewegungsgleichungen
%     mit Hilfe versch. Gleichungsloeser, welche
%     von MATLAB bereitgestellt werden
%
%*****************************************************

disp(' ')
disp('-----------------')
disp('Nun werden die Bewegungsgleichungen numerisch integriert !')


if MAXDEG == 0
   disp('Keplerproblem : V = V0')
   dgldat = 'bwdgl20';

else
   disp( [ 'Entwicklungsgrad der KF-Entwicklung : ', num2str(MAXDEG) ] )
   dgldat = 'bwdgl21';
end




%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
% Oeffnen der Datei fuer Kontrollausgabe :
%------------------------------------------

global PERD TENDE
global KTRID
TENDE = tfinal;
PERD = per;
KTRID = fopen(ktraus, 'w');
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>

% globale Variable, in welche die Integrationszeitpunkte
% geschrieben werden (dynamisch verwalteter Vektor) :

global TINT
TINT = 0;
TINT = zeros(1,10);
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>


t1 = clock;
%-----------------------------------------------------
   switch intmid
     case 1,
       disp('verwendeter Algorithmus :  ode23')
       verfs = 'ode 23';			% "Verfahrens-String"
       [t, y] = ode23(dgldat, tspan, awktqi, options);

     case 2,
       disp('verwendeter Algorithmus :  ode45')
       verfs = 'ode 45';			% "Verfahrens-String"
       [t, y] = ode45(dgldat, tspan, awktqi, options);

     case 3,
       disp('verwendeter Algorithmus :  ode113')
       verfs = 'ode 113';			% "Verfahrens-String"
       [t, y] = ode113(dgldat, tspan, awktqi, options);

     case 4,
       disp('verwendeter Algorithmus :  ode15s')
       verfs = 'ode 15s';			% "Verfahrens-String"
       [t, y] = ode15s(dgldat, tspan, awktqi, options);

   end
%-----------------------------------------------------
t2 = clock;




%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
%---------------------------------------------
% Schliessen der Datei fuer Kontrollausgabe :
%---------------------------------------------
ktrzu = fclose(KTRID);
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>


%=====================================
%    Ende der numer. Integration
%=====================================


disp(' ')
disp('-----------------')
disp('Die numer. Integration ist durchgefuehrt.')


%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
%oooooooooooooooooooooooooooooooooooooooooooooooooooo
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>


%****************************************
%
%	----- Ausgabeteil -----
%
%****************************************

%============================================
% statist. Daten des Integrationsprozesses :
%============================================

disp('-----------------')
disp('statist. Daten des Integrationsprozesses :')

dt = ( t2(6) + t2(5)*60 + t2(4)*3600 + t2(3)*86400)...
    - ( t1(6) + t1(5)*60 + t1(4)*3600 + t1(3)*86400);
disp(' ')
disp( [ '    benoetigte Rechenzeit dt : ', num2str(dt), ' sec' ] )




disp(' ')
lt = length(t);
sy = size(y);

disp( [ '    [ lt = length(t), sy = size(y) ] :  ', ...
        '[ ', num2str(lt), ',  ', num2str(sy(1)), ...
        ' x ', num2str(sy(2)) ' ]'  ] )

disp(' ')
disp( [ '    Anzahl K an Funktionsauswertungen :  ', num2str(K) ] )

disp(' ')
disp('>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>')
disp(' ')




disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')




%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>



%======================================
% graph. Ausgabe der Intervallaengen
%======================================

%+++++++++++++++++++++++++++++++++++++++++++++++++++++++
if ghav1 == 1		% (im Programmkopf festgelegt)


  % Berechnung der Intervallaengen (Schrittweiten)
  % waehrend der Integration :
  %------------------------------------------------

  dtig = zeros(1,K);
  for i6 = 2:K
      dtig(i6) = TINT(i6) - TINT(i6-1);
  end

  disp('Mittelwert und Standardabweichung der Schrittweiten ')
  disp('waehrend der Integration :')
  mwdtig = mean(dtig)
  stabdtig = std(dtig)


  tk = 1:1:K;

  subplot(1,1,1)
  plot(tk, dtig)
  title( { 'Schrittweiten waehrend der Integration', ...
           ['intvid = ' num2str(intvid) ...
            ',  ivlaus = ' num2str(ivlaus)] } )
  xlabel('K (Nr. des Fkts.aufrufes)')
  ylabel('Delta t [s]')


  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')


  eval ( [ 'print -deps ' plstr15 ] )



  % Berechnung der Intervallaengen nach der Interpolation :
  %--------------------------------------------------------
  dtip = zeros(1,lt);
  dtip(1) = 0;

  for i7 = 2:lt
      dtip(i7) = t(i7) - t(i7-1);
  end

  disp('Mittelwert und Standardabweichung der Zeitintervalle')
  disp('nach der Interpolation :')
  mwdtip = mean(dtip)
  stabdtip = std(dtip)


  subplot(1,1,1)
  plot(t, dtip)
  title( { 'Intervallaengen nach der Interpolation', ...
           ['intvid = ' num2str(intvid) ...
            ',  ivlaus = ' num2str(ivlaus)] } )
  xlabel('Zeit [s]')
  ylabel('Delta t [s]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')


  eval ( [ 'print -deps ' plstr16 ] )



end				% Ende ghav1
%+++++++++++++++++++++++++++++++++++++++++++++++++++++++


%============================================================
% graph. Ausgabe der Differenzen zw. den Keplerelementen
% der Nullepoche (t = t0) und den aktuellen Keplerelementen
% nach der Interpolation
%============================================================

disp(' ')
disp('-----------------')
disp('Ausgabe der Differenzen zw. den Keplerelementen')
disp('  der Nullepoche (t = t0) und den aktuellen Keplerelementen')
disp('  nach der Interpolation ...')

  %-------------------------------------------
  % Umrechnen der interpol. kartes. Koord. in Keplerel.:
  disp(' ')
  disp('  hierzu : Umrechnen der interpol. kartes. Koord. in Keplerelemente ...')
  ykep= zeros(6,lt);


  % Umrechnung :
  for i1 = 1:lt
      ykep(1:6,i1) = koumr(y(i1,1:6)', 3);		% mumr = 3
  end
  %-------------------------------------------

% Winkel in Altgrad:
ykep(3:6,:) = ykep(3:6,:)*RHO;

%--------------------------------

%++++++++++++++++++++++++++++++++++++++++++++++++++++
% Erstellen eines Vektors awvek mit den Keplerelementen
% der Nullepoche (t = t0) fuer alle weiteren Epochen
% (gleichmaessiges Hochzaehlen der mittl. Anomalie M)

disp(' ')
disp('-----------------')
disp('Erzeugung von AW-Vektoren fuer alle Zeitpunkte :')

% Umrechnen der Anfangswerte in Keplerel., falls aweid ~= 3
awvek = zeros(6,lt);
awkep = zeros(6,1);

if aweid ~= 3		% Umrechnung der AWe in Keplerelemente
   awkep(1:6) = koumr(awktqi(1:6), 3);		% mumr = 3
else
   awkep(1:6) = awor(1:6);
end



% Erstellung des Vektors awvek :
disp(' ')
disp('  Erstellen des Vektors awvek')

for i2 = 1:lt
    awvek(1:6, i2) = awkep(1:6);
end

  %------------------------------------------
  % Hochzaehlen der mittl. Anomalie M :
  %------------------------------------
  %  mittl. Anomalie zur Nullepoche (t = t0) : awkep(6,1)
  %  mittl. Geschwindigkeit zur Nullepoche (t = t0):
  disp(' ')
  disp('  Hochzaehlen der mittl. Anomalie M')
  disp('  gleichzeitig : Berechnung der analyt. Vorgabe (Keplerellipse)')

  mtgsk0 = sqrt(MUE / awkep(1)^3);
  disp(' ')
  disp( [ 'mittl. Geschwindigkeit mtgsk0 zur Nullepoche (t = t0) :  ', ...
         num2str(mtgsk0*RHO) ' Altgrad/sec' ] )


  % Perigaeumsdurchgangszeit tpe/0 :
  tpe = t0 - awkep(6)/mtgsk0;
  disp( [ 'Perigaeumsdurchgangszeit tpe/0 zur Nullepoche (t = t0) :  ', ...
         num2str(tpe) ' sec' ] )


  h1 = 0; h2 = 0;
  yanlyt = zeros(6, lt);


  % Hochzaehlen :
  %---------------
  for i3 = 1:1:lt

     % aktuelle mittl. Anomalie h1 = M(t) aus [0, ...]:
       h1 = mtgsk0 * ( t(i3) - tpe);

     % Anzahl h2 an bisherigen Erdumrundungen :
       h2 = fix(h1 / (2*pi));

     % aktuelle mittl. Anomalie M(t) aus [0, 2*pi]:
       awvek(6,i3) = h1 - h2*2*pi;	% [Bogenmass]


     %^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
     % Berechnung kartes. Koord. aus den mitgefuehrten AWen
     % in Keplerelementen ( = awvek = analyt. Vorgabe)

     yanlyt(:, i3) = koumr(awvek(1:6, i3), 4);		% mumr = 4

     %^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

  end
  %====================================

%------------------------------------------

% Winkel in Altgrad:
awvek(3:6,:) = awvek(3:6,:)*RHO;
%++++++++++++++++++++++++++++++++++++++++++++++++++++

  %-------------------------------------------------------------
  % Falls AWe in Keplerelementen (aweid = 3), wurden 
  % die Original-AWe (awor) fuer die numer. Integration
  % in kartes. Koord. (awkt) umgerechnet und diese hier
  % wieder zurueck in Keplerelemente (ykepin);
  % dabei koennen numer. Abweichungen zu den Original-AWen
  % auftreten;
  % daher werden im Falle aweid = 3 die Original-AWe
  % zu Beginn von ykepin gesetzt :

  ykep(1:6,1) = awvek(1:6,1);

  %-------------------------------------------------------------

%======================================================
% Berechnung der Stoerungen in den Keplerelementen :
%----------------------------------------------------
da = zeros(1,lt);
de = zeros(1,lt);
di = zeros(1,lt);
dko = zeros(1,lt);
dgo = zeros(1,lt);
dm = zeros(1,lt);

%  for i1 = 1:1:lt
da = ykep(1,:) - awvek(1,:);
de = ykep(2,:) - awvek(2,:);
di = ykep(3,:) - awvek(3,:);
dko = ykep(4,:) - awvek(4,:);
dgo = ykep(5,:) - awvek(5,:);
dm = ykep(6,:) - awvek(6,:);
%  end

%======================================

  %------------------------------------------------------
  % Uberpruefung bei allen Winkeln (i, KO, GO, M),
  % ob Uberschlag wg. Wechsel 360/0 Altgrad vorliegt und
  % ggf. Bereinigung durch Zu-/Abschlag von 360 in awvek :

  for i4 = 1:1:lt

    % Inklination i :
    if di(i4) > 200
        di(i4) = di(i4) - 360;
    elseif di(i4) < -200
        di(i4) = di(i4) + 360;
    end


    % Klein-Omega KO :
    if dko(i4) > 200
        dko(i4) = dko(i4) - 360;
    elseif dko(i4) < -200
        dko(i4) = dko(i4) + 360;
    end


    % Gross-Omega GO :
    if dgo(i4) > 200
        dgo(i4) = dgo(i4) - 360;
    elseif dgo(i4) < -200
        dgo(i4) = dgo(i4) + 360;
    end


    % mittl. Anomalie :
    if dm(i4) > 200
        dm(i4) = dm(i4) - 360;
    elseif dm(i4) < -200
        dm(i4) = dm(i4) + 360;
    end

  end
  %-----------------------------------------------------

%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>

%========================================================
% Einzelplots der Stoerungen in den Keplerelementen :
%-----------------------------------------------------

  subplot(1,1,1)
  plot(t, da,'r')
  title( { 'da = a(t) - a0', 'a(t) aus interpolierten kartes. Koord.' } )
  xlabel('Zeit [s]'), ylabel('[m]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')

  eval ( [ 'print -deps ' plstr2 ] )



  subplot(1,1,1)
  plot(t, de,'g')
  title( { 'de = e(t) - e0', 'e(t) aus interpolierten kartes. Koord.' } )
  xlabel('Zeit [s]'), ylabel('[/]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')

  eval ( [ 'print -deps ' plstr3 ] )



  subplot(1,1,1)
  plot(t, di,'b')
  title( { 'di = i(t) - i0', 'i(t) aus interpolierten kartes. Koord.' } )
  xlabel('Zeit [s]'), ylabel('[Altgrad]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')

  eval ( [ 'print -deps ' plstr4 ] )



  subplot(1,1,1)
  plot(t, dko,'r')
  title( { 'KO(t) - KO/0', 'KO(t) aus interpolierten kartes. Koord.' } )
  xlabel('Zeit [s]'), ylabel('[Altgrad]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'], ...
           ['KO/0 = ' num2str(awkep(4)*RHO) ' Altgrad'] } )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')

  eval ( [ 'print -deps ' plstr5 ] )



  subplot(1,1,1)
  plot(t, dgo,'g')
  title( { 'GO(t) - GO/0', 'GO(t) aus interpolierten kartes. Koord.' } )
  xlabel('Zeit [s]'), ylabel('[Altgrad]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'], ...
           ['GO/0 = ' num2str(awkep(5)*RHO) ' Altgrad'] } )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')

  eval ( [ 'print -deps ' plstr6 ] )



  subplot(1,1,1)
  plot(t, dm,'b')
  title( { 'dM = dM(t) - dM0', 'M(t) aus interpolierten kartes. Koord.' } )
  xlabel('Zeit [s]'), ylabel('[Altgrad]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'], ...
           ['M0 = ' num2str(awkep(6)*RHO) ' Altgrad'] } )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')

  eval ( [ 'print -deps ' plstr7 ] )

%-----------------------------------------------------------

%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>

%=========================================================
% graph. Ausgabe der  numer. berechneten Bahn 
% und der Bahn der analyt. Vorgabe (Keplerellipse)
%----------------------------------------------------

subplot(1,2,1)
plot3(yanlyt(1,:), yanlyt(2,:), yanlyt(3,:))
title( { '3D-Trajektorie der analyt. Vorgabe', '(Keplerellipse)' } )
xlabel('X [m]')
ylabel('Y [m]')
zlabel('Z [m]')
grid on

subplot(1,2,2)
plot3(y(:,1), y(:,2), y(:,3))
title( { '3D-Trajektorie der numer. berechneten Bahn' } )
xlabel('X [m]')
ylabel('Y [m]')
zlabel('Z [m]')
grid on


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')

eval ( [ 'print -deps ' plstr14 ] )
%=========================================================



%==============================================================
% Berechnung der Betraege der Differenzvektoren zw.
% numer. berechneter Bahn und der Bahn der analyt. Vorgabe
%-----------------------------------------------------------

disp(' ')
disp('-----------------')
disp('Berechnung der Differenzvektoren in kartes. Koord.')
disp('  und deren Betraege fuer jeden Zeitpunkt')
disp('  zw. der numer. berechneten Bahn und der Bahn der analyt. Vorgabe')
disp('  (Keplerellipse) ')
dovek = zeros(3,lt);		% Vektor mit Differenzvektoren im Ortsvektor
btdov = zeros(1,lt);		% Vektor mit Betraegen der
				% Differenzvektoren im Ortsvektor
for i5 = 1:1:lt
    dovek(:, i5) = y(i5, 1:3)' - yanlyt(1:3, i5);
    btdov(i5) = sqrt(dovek(:, i5)' * dovek(:, i5));
end


% graph. Ausgabe :
%-------------------

subplot(1,2,1)
plot(t, dovek(1,:),'r',  t, dovek(2,:),'g',  t, dovek(3,:),'b')
title( { 'Differenzen zw. numer. berechneter Bahn u.', ...
         'analyt. Vorgabe (dx : rot,  dy : gruen,  dz : blau' } )
xlabel('Zeit [s]')
ylabel('[m]')

subplot(1,2,2)
plot(t, btdov,'r')
title('Betraege der Differenzvektoren')
xlabel('Zeit [s]')
ylabel('[m]')

gtext( { ['Verfahren : ' verfs], ...
         ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
         ['anzvu = ' num2str(anzvu)], ...
         ['MAXDEG = ' num2str(MAXDEG)], ...
         ['a0 = ' num2str(awkep(1)) ' m'], ...
         ['e0 = ' num2str(awkep(2))], ...
         ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )



disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')

  eval ( [ 'print -deps ' plstr1 ] )

%===============================================


%>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>


%====================================================================
% graph. Ausgabe der geloesten kartes. Koord. nach der Interpolation
% und Auslesen in Datei (auskar)
% (falls ausid1 = 1)
%====================================================================

if ausid1 == 1

  disp(' ')
  disp('-----------------')
  disp('Ausgabe der Satellitenoerter in kartes. Koordinaten ...')

  subplot(1,2,1)
  plot(t, y(:,1),'r',  t, y(:,2),'g',  t, y(:,3),'b')
  title( { 'Ortskomponenten im qiS', ...
           'x : rot,  y : gruen, z : blau' } )
  xlabel('Zeit [s]')
  ylabel('[m]')

  subplot(1,2,2)
  plot(t, y(:,4),'r',  t, y(:,5),'g',  t, y(:,6),'b')
  title( { 'Geschw.komponenten im qiS', ...
           'dx/dt : rot,  dy/dt : gruen, dz/dt : blau' } )
  xlabel('Zeit [s]')
  ylabel('[m/s]')


  % Auslesen der kartes. Koord. in Datei

  dataus = fopen(auskar, 'w');

  anzaus = fprintf(dataus, ...
		'%f %f %15.10f %15.10f %15.10f %15.10f %f\n', [t'; y']);
  zu = fclose(dataus);


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter ...')


end						% Ende ausid1

%-------------------------------------------------


%-------------------------------------------------
%===================================
% graph. Ausgabe der sphaer. Koord.
% und Auslesen in Datei (aussph)
% (falls ausid2 = 1)
%===================================

if ausid2 == 1

  disp(' ')
  disp('-----------------')
  disp('Ausgabe der Satellitenoerter in sphaer. Koordinaten ...')

  %-------------------------------------------
  % Umrechnen der kartes. Koord. in sphaer. Koord. (im qiS) :
  yqisph = zeros(6,lt);

  for i1 = 1:lt
      yqisph(1:6,i1) = koumr(y(i1,1:6)', 1);		% mumr = 1
  end
  %-------------------------------------------
  % Winkel in Altgrad:
  yqisph(2:3,:) = yqisph(2:3,:)*RHO;
  yqisph(5:6,:) = yqisph(5:6,:)*RHO;
  %----------------------------------


  subplot(2,3,1)
  plot(t, yqisph(1,:),'r')
  title('Radius')
  xlabel('Zeit'), ylabel('[m]')

  subplot(2,3,2)
  plot(t, yqisph(2,:),'g')
  title('Breite phi')
  xlabel('Zeit'), ylabel('[Altgrad]')

  subplot(2,3,3)
  plot(t, yqisph(3,:),'b')
  title('Laenge lambda')
  xlabel('Zeit'), ylabel('[Altgrad]')


  subplot(2,3,4)
  plot(t, yqisph(4,:),'r')
  title('dr/dt'), xlabel('Zeit'), ylabel('[m/s]')

  subplot(2,3,5)
  plot(t, yqisph(5,:),'g')
  title('d(phi)/dt')
  xlabel('Zeit'), ylabel('[Altgrad/s]')

  subplot(2,3,6)
  plot(t, yqisph(6,:),'b')
  title('d(lambda)/dt')
  xlabel('Zeit'), ylabel('[Altgrad/s]')


  % Auslesen der sphaer. Koord. in Datei

  dataus= fopen(aussph, 'w')

  anzaus = fprintf(dataus, ...
		'%f %f %15.10f %15.10f %15.10f %15.10f %f\n', [t'; yqisph]);
  zu = fclose(dataus);


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter')


end					% Ende ausid2

%-----------------------------------------------


%-----------------------------------------------
%=====================================
% graph. Ausgabe der Keplerelemente
% und Auslesen in Datei (auskep)
% (falls ausid3 = 1)
%=====================================

if ausid3 == 1

  disp('Ausgabe der Satellitenoerter in oskulierenden Keplerelementen ...')


%======================================
% Einzelplots der Keplerelemente :
%-----------------------------------



  subplot(1,1,1)
  plot(t, ykep(1,:),'r')
  title('a')
  xlabel('Zeit [s]'), ylabel('[m]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )

  eval ( [ 'print -deps ' plstr8 ] )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter')



  subplot(1,1,1)
  plot(t, ykep(2,:),'g')
  title('e')
  xlabel('Zeit [s]'), ylabel('[/]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )

  eval ( [ 'print -deps ' plstr9 ] )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter')



  subplot(1,1,1)
  plot(t, ykep(3,:),'b')
  title('i')
  xlabel('Zeit [s]'), ylabel('[Altgrad]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )

  eval ( [ 'print -deps ' plstr10 ] )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter')



  subplot(1,1,1)
  plot(t, ykep(4,:),'r')
  title('Klein-Omega')
  xlabel('Zeit [s]'), ylabel('[Altgrad]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )

  eval ( [ 'print -deps ' plstr11 ] )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter')



  subplot(1,1,1)
  plot(t, ykep(5,:),'g')
  title('Gross-Omega')
  xlabel('Zeit [s]'), ylabel('[Altgrad]')

  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )

  eval ( [ 'print -deps ' plstr12 ] )


disp('-----------------')
disp('Enter druecken')
pause
disp('Es geht weiter')



  subplot(1,1,1)
  plot(t, ykep(6,:),'b')
  title('M')
  xlabel('Zeit [s]'), ylabel('[Altgrad]')


  gtext( { ['Verfahren : ' verfs], ...
           ['RelTol = ' num2str(reltol) ', AbsTol = ' num2str(abstol)], ...
           ['anzvu = ' num2str(anzvu)], ...
           ['MAXDEG = ' num2str(MAXDEG)], ...
           ['a0 = ' num2str(awkep(1)) ' m'], ...
           ['e0 = ' num2str(awkep(2))], ...
           ['i0 = ' num2str(awkep(3)*RHO) ' Altgrad'] } )

  eval ( [ 'print -deps ' plstr13 ] )


  % Auslesen der Keplerelemente in Datei

  dataus = fopen(auskep, 'w');

  anzaus = fprintf(dataus, ...
		'%f %f %15.10f %15.10f %15.10f %15.10f %f\n', [t'; ykep]);
  zu = fclose(dataus);


end				% Ende ausid3

%-----------------------------------------------


%******************
%
%   Programmende
%
%******************
