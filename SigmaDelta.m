function SigmaDelta(varargin)

%%Figure erzeugen
f_width = 200;
f_height = 60;
f = figure('Visible','off', 'Units', 'characters', 'Position',[1, 1, f_width, f_height], 'NumberTitle', 'off',...
           'Resize', 'on',...
           'Name', 'Demo - Sigma-Delta Umsetzer');
       
%%Systemfarben als Hintergrundfarben setzen       
defaultBackground = get(0,'defaultUicontrolBackgroundColor');
set(f,'Color',defaultBackground);

handles.SigDelDemo = f;

%%Blockschaltbild laden und zeichnen
handles.Block_Axes  = axes('Parent', handles.SigDelDemo, 'Units', 'normalized', 'position', [1/10, 5/7, 8/10, 2/7]);
image(imread('SigmaDelta.png'), 'parent', handles.Block_Axes);
set(handles.Block_Axes, 'XTick', [], 'YTick', []);

%%Maximale Eingangsamplitude des Delta-Sigma Wandlers
A = 10;
%%Abtastfrequenz des Modulators (1-Bit Quantisierers)
f_a = 1e6;

%%Anzahl an 1-Bit Werten über die gemittelt wird (Moving Average)
B = 12;

%%ungefähr gewünschte Anzahl an angezeigten Zeitschritten (exakte wird Zahl
%%als Vielfaches der Blocklänge des Mittelwertbilders berechnet
N = 200;

L=(floor(N/B)+1)*B;
M=L/B;  %Anzahl der digitalisierter Werte die angezeigt werden

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%Eingangssignal
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%Sinus
%%Signalfrequenz (<<f_a!)
f_s = f_a / 100/pi;
sig = @(t)0.8*A*sin(2*pi*f_s*t);

%%Alternativ: Konstantes Signal
%sig = @(t)0.4*A;



%Signalfenster hinzufügen
handles.u_Axes  = axes('Parent', handles.SigDelDemo, 'Units', 'normalized', 'position', [1/10, 4/7, 8/10, 1/7], 'YLim', [-A, A], 'XLim', [0, L]);
handles.r_Axes  = axes('Parent', handles.SigDelDemo, 'Units', 'normalized', 'position', [1/10, 3/7, 8/10, 1/7], 'YLim', [-A, A], 'XLim', [0, L]);
handles.q_Axes  = axes('Parent', handles.SigDelDemo, 'Units', 'normalized', 'position', [1/10, 2/7, 8/10, 1/7], 'YLim', [-A, A], 'XLim', [0, L]);
handles.e_Axes  = axes('Parent', handles.SigDelDemo, 'Units', 'normalized', 'position', [1/10, 1/7, 8/10, 1/7], 'YLim', [-A, A], 'XLim', [0, L]);
handles.uq_Axes = axes('Parent', handles.SigDelDemo, 'Units', 'normalized', 'position', [1/10, 0/7, 8/10, 1/7], 'YLim', [-A, A], 'XLim', [0, M]);
AxesVec = [handles.u_Axes, handles.q_Axes, handles.r_Axes, handles.e_Axes];

%Knöpfe erzeugen
handles.StartPauseBttn = uicontrol(f, 'Style', 'pushbutton', 'String', 'Run', 'Units', 'normalized', 'position', [0/10, 6/7, 0.5/7, 0.3/7], 'Callback', {@StartPause_Click});
handles.StepBttn = uicontrol(f, 'Style', 'pushbutton', 'String', 'Step', 'Units', 'normalized', 'position', [0/10, 5/7, 0.5/7, 0.3/7], 'Callback', {@Step_Click}, 'Enable', 'on');

%Figure auf dem Bildschirm zentrieren und sichtbar machen
movegui(f, 'center');
set(f, 'Visible', 'on');
%Handles Datenstruktur in figure speichern
guidata(f, handles);

%%Puffer anlegen
u_buf = zeros(1, L);
e_buf = zeros(1, L);
n_buf = zeros(1, L);
r_buf = zeros(1, L);
q_buf = zeros(1, L);
uq_buf = zeros(1, M);

n=0; %diskreter Zeitindex
k=0; %diskreter Zeitindex nach MA-Filter

%%die Werte 'run' und 'step' steuern ob das Programm läuft, hält oder einen
%%Einzelschritt macht.
setappdata(f, 'run', false);
setappdata(f, 'step', false);
while ishandle(f)
    %Da am Ende der Schleife ein 'drawnow' steht, kann diese Schleife
    %unterbrochen werden um Callbacks (z.B. von den Knöpfen) zu bearbeiten.
    %Diese können 'run' und 'step' modifizieren, daher müssen Sie bei jedem
    %Schleifendurchlauf neu ausgelesen werden
    run  = getappdata(f, 'run');
    step = getappdata(f, 'step');
    
    if run
        t = n/f_a; %kontinuierliche Zeit
        i_buf = mod(n, L); %index für die buffer
        i_buf_n1 = mod(n-1, L);

        %e, diskret aufintegriert
        r_buf(i_buf+1) = r_buf(i_buf_n1+1) + e_buf(i_buf_n1+1);
        
        %q ist r auf ein bit quantisiert
        d=r_buf(i_buf+1) >= 0;
        q_buf(i_buf+1) = A * (d - ~d);
        
        %n der Quantisierungsfehler bei dieser 1 Bit Umsetzung
        n_buf(i_buf+1) = q_buf(i_buf+1) - e_buf(i_buf_n1+1);    

        %u wird vom Eingangssignal bestimmt
        u_buf(i_buf+1) = sig(t);
        
        %e = u-q
        e_buf(i_buf+1) = u_buf(i_buf+1) - q_buf(i_buf+1);

        %Mittelwert berechnen, wenn genug 1-Bit Werte vorliegen
        if mod(i_buf+1, B)==0
            %%MA Wert berechnen
            n_start = i_buf+1-B;
            n_end   = i_buf+1;
            k = floor(i_buf/B);

            uq_buf(k+1) = mean(q_buf(n_start+1:n_end));
        end

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        %Anzeigen der Signale
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        plot(handles.u_Axes, [u_buf(i_buf+2:end), u_buf(1:i_buf+1)]);
        stairs(handles.q_Axes, [q_buf(i_buf+2:end), q_buf(1:i_buf+1)], 'r');
        stairs(handles.r_Axes, [r_buf(i_buf+2:end), r_buf(1:i_buf+1)]);
        stairs(handles.e_Axes, [e_buf(i_buf+2:end), e_buf(1:i_buf+1)]);

        stem(handles.uq_Axes, [uq_buf(k+2:end), uq_buf(1:k+1)], 'k');

        set(AxesVec, 'YLim', [-2*A, 2*A], 'XLim', [0, L], 'XTick', [], 'YTick', [0], 'YGrid', 'on');
        set(handles.uq_Axes, 'YLim', [-2*A, 2*A], 'XLim', [0, M], 'XTick', [], 'YTick', []);

        ylabel(handles.u_Axes, 'u(t)');
        ylabel(handles.q_Axes, 'q(t)');
        ylabel(handles.r_Axes, 'r(t)');
        ylabel(handles.e_Axes, 'e(t)');
        ylabel(handles.uq_Axes, 'u_k');    

        %%Nächster Zeitschritt
        n = n+1;
    end
    
    if step %Wenn 'step' gesetzt war, nach dem aktuellen Schritt den Lauf
            %beenden
        setappdata(f, 'run', false);
        setappdata(f, 'step', false);
    end
    
    drawnow; %%flusht die Event Queue, d.h. hier wird Pause gemacht um
    %%die Callbacks der Buttons zu behandeln und die Anzeige vorzunehmen
end

function StartPause_Click(hObject, evnt)
    handles = guidata(hObject);
    
    if strcmp(get(hObject, 'String'), 'Pause')
        String = 'Run';
        run = false;
        set(handles.StepBttn, 'Enable', 'on');
    else
        String = 'Pause';
        run = true;
        set(handles.StepBttn, 'Enable', 'off');
    end
    set(hObject, 'String', String);
    setappdata(handles.SigDelDemo, 'run', run);
    
    
function Step_Click(hObject, evnt)
    handles = guidata(hObject);
    setappdata(handles.SigDelDemo, 'run', true);
    setappdata(handles.SigDelDemo, 'step', true);