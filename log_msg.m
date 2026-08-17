function log_msg(level, varargin)
    global LOG_CONFIG;
    if isempty(LOG_CONFIG)
        log_init('test_log.txt', 'w'); % 未初始化时的默认配置
    end
    log_file = LOG_CONFIG.filename;

    % 1. 获取时间与位置信息
    asctime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
    st = dbstack;
    if length(st) > 1
        pathname = st(2).file; lineno = st(2).line;
    else
        pathname = 'command_line'; lineno = 0;
    end

    % 2. 解析参数
    msg_parts = cell(1, length(varargin));
    for i = 1:length(varargin)
        msg_parts{i} = parse_variable(varargin{i});
    end
    formatted_msg = strjoin(msg_parts, ' ');

    % 3. 拼装日志
    log_line = sprintf('%s - %s[line:%d] - %s: %s\n', ...
        asctime, pathname, lineno, upper(level), formatted_msg);

    % 4. 输出到控制台与文件（始终用追加模式 'a'）
    fprintf('%s', log_line);
    fid = fopen(log_file, 'a', 'n', 'UTF-8');
    if fid ~= -1
        fprintf(fid, '%s', log_line);
        fclose(fid);
    end
end

% 内部辅助函数：自动把任意 MATLAB 变量转成文本格式
function str = parse_variable(val)
    if ischar(val) || isstring(val)
        str = char(val);
    elseif isscalar(val) && (isnumeric(val) || islogical(val))
        str = num2str(val);
    else
        % 对于矩阵、多维数组、结构体等复杂类型
        raw_str = evalc('disp(val)');
        
        % 1. 按行拆分文本
        lines = splitlines(raw_str);
        
        % 2. 逐行剔除首尾空格（解决 strtrim 对多行文本只剔除第1行开头的 bug）
        trimmed_lines = cellfun(@strtrim, lines, 'UniformOutput', false);
        
        % 3. 过滤掉空行
        valid_lines = trimmed_lines(~cellfun(@isempty, trimmed_lines));
        
        % 4. 统一给每一行加上 4 个空格缩进
        if ~isempty(valid_lines)
            indented_lines = cellfun(@(l) ['    ', l], valid_lines, 'UniformOutput', false);
            str = ['' newline strjoin(indented_lines, newline)];
        else
            str = '';
        end
    end
end