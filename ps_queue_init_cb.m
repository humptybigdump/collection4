function ps_queue_init_cb(blk,service_rates,alpha,shape_parameters,Seed,show_d,show_n,show_w,show_ew,show_s,show_es,show_td,show_ed)

if numel(service_rates) ~= numel(alpha)
    error('The vectors of service rates and path weights must have the same dimension!');
end
if numel(service_rates) ~= numel(shape_parameters)
    error('The vectors of service rates and shape parameters must have the same dimension!');
end
if numel(alpha) ~= numel(shape_parameters)
    error('The vectors of path weights and shape parameters must have the same dimension!');
end


% Reset model
depth = str2double(get_param([blk '/Output Switch'],'NumberOutputPorts'));

if depth > 1
    for i = depth:-1:2
        str = num2str(i);
        delete_line(blk,['Output Switch/RConn' str],['Erlang Queuing System' str '/LConn1']);
        delete_line(blk,['Erlang Queuing System' str '/RConn1'],['Path Combiner/LConn' str]);
        delete_block([blk '/Erlang Queuing System' str]);
    end
end


% Build model
y_offset = 90;
server_pos = get_param([blk '/Erlang Queuing System1'],'Position');

set_param([blk '/Erlang Queuing System1'],'mu',num2str(service_rates(1)));
set_param([blk '/Erlang Queuing System1'],'r',num2str(shape_parameters(1)));

set_param([blk '/Output Switch'],'NumberOutputPorts',num2str(numel(service_rates)));
set_param([blk '/Path Combiner'],'NumberInputPorts',num2str(numel(service_rates)));

for i = 2:numel(service_rates)
    str = num2str(i);
    add_block([blk '/Erlang Queuing System1'], [blk '/Erlang Queuing System' str],...
        'Position',server_pos + [0 (i - 1) * y_offset 0 (i - 1) * y_offset],...
        'mu',num2str(service_rates(i)),...
        'r',num2str(shape_parameters(i)),...
        'Seed',num2str(Seed + 5 * i));
    add_line(blk,['Output Switch/RConn' str],['Erlang Queuing System' str '/LConn1'],'autorouting','on');
    add_line(blk,['Erlang Queuing System' str '/RConn1'],['Path Combiner/LConn' str],'autorouting','on');
end


% Init pins
stat_pins_init_cb(blk,show_d,show_n,show_w,show_ew,show_s,show_es,show_td,show_ed);