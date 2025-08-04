function status = Outpt(t,y,solverState)
  global transfer
  global outp
  f = fieldnames(transfer);

  status = 0;
  switch solverState
      case "init"
          outp = struct();
          for i1=1:length(fieldnames(transfer))
           outp.(f{i1}) = [];
          end
          % disp(solverState)
      case ""
          for i1=1:length(fieldnames(transfer))
          outp.(f{i1})(end+1,:) = transfer.(f{i1}).';
          end
          % disp(solverState)
      case "done"
  end
end