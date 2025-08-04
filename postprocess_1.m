classdef postprocess
    properties
        f
        modelobj
        figure_size = 1e3*[0.15    0.1    1.2    0.65];
    end
    methods
        function modelobj = plot3DModel(pp,modelobj,simobj,resultobj)
            pp.f = figure(1);
            set(pp.f,'color','white','Position',pp.figure_size)

            pp.f.UserData.frame     = 1;
            pp.f.UserData.stop      = false;
            pp.modelobj = pp.FirstPlot3DModel(modelobj,simobj);


            pp.f.UserData.UiProbs.b_width = 50;
            pp.f.UserData.UiProbs.b_height = 23;
            pp.f.UserData.b_play = uicontrol('Parent',pp.f,'Style','pushbutton','Position',[81+pp.f.UserData.UiProbs.b_width,54,pp.f.UserData.UiProbs.b_width,pp.f.UserData.UiProbs.b_height],'string',"▶");
            pp.f.UserData.b_play.Callback = @(es,ed) pp.runPlot3DModel(simobj,resultobj);

            pp.f.UserData.b_pause = uicontrol('Parent',pp.f,'Style','pushbutton','Position',[81+2*pp.f.UserData.UiProbs.b_width,54,pp.f.UserData.UiProbs.b_width,pp.f.UserData.UiProbs.b_height],'string',"⏸",'enable','off');
            pp.f.UserData.b_pause.Callback = @(es,ed) pp.pausePlot();

            pp.f.UserData.b_reset = uicontrol('Parent',pp.f,'Style','pushbutton','Position',[81,54,pp.f.UserData.UiProbs.b_width,pp.f.UserData.UiProbs.b_height],'string',"⏮",'enable','on');
            pp.f.UserData.b_reset.Callback = @(es,ed) pp.resetPlot(simobj,resultobj);

            pp.f.UserData.b_edit = uicontrol('Parent',pp.f,'Style','edit','Position',[81+3*pp.f.UserData.UiProbs.b_width,54,pp.f.UserData.UiProbs.b_width,pp.f.UserData.UiProbs.b_height],'string',pp.f.UserData.frame,'enable','on');
            pp.f.UserData.b_edit.Callback = @(es,ed) pp.editFramePlot(simobj,resultobj);
        end
        function  runPlot3DModel(pp,simobj,resultobj)
            pp.f.UserData.b_play.Enable  = 'off';
            pp.f.UserData.b_pause.Enable = 'on';
            pp.f.UserData.b_reset.Enable = 'off';
            pp.f.UserData.b_edit.Enable = 'off';
            pp = pp.updatePlot3DModel(simobj,resultobj);
        end
        function pausePlot(pp)
            pp.f.UserData.stop = true;
        end

        function resetPlot(pp,simobj,resultobj)
            pp.f.UserData.frame = 1;
            pp.f.UserData.b_edit.String = num2str(1);
            pp.modelobj = pp.nthPlot3DModel(simobj,resultobj,1);
        end
        function editFramePlot(pp,simobj,resultobj)
            try 
                frame = round(str2double(pp.f.UserData.b_edit.String));
                pp.modelobj = pp.nthPlot3DModel(simobj,resultobj,frame);
            catch
            end
        end
        function pp = updatePlot3DModel(pp,simobj,resultobj)
            for frame=pp.f.UserData.frame:length(resultobj.t)
                pp.f.UserData.b_edit.String = num2str(frame);
                pp.modelobj = pp.nthPlot3DModel(simobj,resultobj,frame);
                if frame==length(resultobj.t)
                    pp.f.UserData.stop = true;
                end
                if pp.f.UserData.stop == true
                    pp.f.UserData.frame   = frame;
                    pp.f.UserData.running = false;
                    pp.f.UserData.stop    = false;
                    pp.f.UserData.b_play.Enable  = 'on';
                    pp.f.UserData.b_pause.Enable = 'off';
                    pp.f.UserData.b_reset.Enable = 'on';
                    pp.f.UserData.b_edit.Enable = 'on';
                    pp.f.UserData.b_edit.String = num2str(frame);
                    break
                end
            end
        end
        function pp = FirstPlot3DModel(pp,modelobj,simobj)
              pp.modelobj = modelobj.FirstPlot3DModel(simobj);
        end
        function pp = nthPlot3DModel(pp,simobj,resultobj,frame)
              pp.modelobj = pp.modelobj.nthPlot3DModel(simobj,resultobj,frame);
        end

    end
end