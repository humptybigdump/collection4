function random_port_switch_init_cb(blk,alpha)

depth = numel(find_system(blk,'SearchDepth',1,'FollowLinks','on','LookUnderMasks','all','BlockType','Sum'));

% reset model
for i = depth:-1:1
    str = num2str(i);
    delete_line(blk,'Uniform Random Number/1',['Compare To Constant' str '/1']);
    delete_line(blk,['Compare To Constant' str '/1'],['Add' str '/2']);
    if i == depth
        delete_line(blk,['Add' str '/1'],'Timed to Event Signal/1');
    end
    if i == 1
        delete_line(blk,'Constant/1',['Add' str '/1']);
    else
        delete_line(blk,['Add' num2str(i - 1) '/1'],['Add' str '/1']);
    end
    delete_block([blk '/Compare To Constant' str]);
    delete_block([blk '/Add' str]);
end
if depth > 0
    add_line(blk,'Constant/1','Timed to Event Signal/1');
end

% build model
constants = cumsum(alpha(1:end - 1)) / sum(alpha);

y_offset = 60;
w = 30;
h = 30;

const_pos = get_param([blk '/Constant'],'Position');
event_pos = get_param([blk '/Timed to Event Signal'],'Position');
add_pos = (const_pos + event_pos ) / 2;
add_pos = [add_pos(1:2) add_pos(1)+w add_pos(2)+h];

for i = 1:numel(constants)
    str = num2str(i);
    add_block('simulink/Logic and Bit Operations/Compare To Constant',[blk '/Compare To Constant' str]);
    set_param([blk '/Compare To Constant' str],'const',num2str(constants(i)));
    set_param([blk '/Compare To Constant' str],'relop','>=');
    pos = const_pos + [0, i * y_offset, 0, i * y_offset];
    set_param([blk '/Compare To Constant' str],'Position',pos);
    add_block('simulink/Math Operations/Add', [blk '/Add' str]);
    set_param([blk '/Add' str],'Position',add_pos + [0, i * y_offset, 0, i * y_offset]);
    add_line(blk,'Uniform Random Number/1',['Compare To Constant' str '/1'],'autorouting','on');
    add_line(blk,['Compare To Constant' str '/1'],['Add' str '/2'],'autorouting','on');
    if i >= 2
        add_line(blk,['Add' num2str(i - 1) '/1'],['Add' str '/1'],'autorouting','on');
    end
end

if numel(alpha) > 1
    delete_line(blk,'Constant/1','Timed to Event Signal/1');
    add_line(blk,'Constant/1','Add1/1','autorouting','on');
    add_line(blk,['Add' num2str(numel(constants)) '/1'],'Timed to Event Signal/1','autorouting','on');
end