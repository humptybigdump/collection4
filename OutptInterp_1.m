function outp = OutptInterp(outp,resultobj)
f = fieldnames(outp);
if length(fieldnames(outp))>1
    for i1=length(fieldnames(outp)):-1:2
        tmp = [];
        for i2=1:size(outp.(f{i1}),2)
            tmp = [tmp spline(outp.t,outp.(f{i1})(:,i2),resultobj.t)];
        end
        outp.(f{i1}) = tmp;
    end
end
