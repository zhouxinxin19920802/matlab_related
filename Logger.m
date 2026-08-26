classdef Logger < handle
    % LOGGER MATLAB 单例日志类 (高度还原 Python logging)
    
    properties
        LogFile = 'test_log.txt'  % 日志文件名
        FileMode = 'w'           % 'w' 覆盖写, 'a' 追加
        Level = 'INFO'           % 输出的最低日志级别: 'DEBUG' < 'INFO' < 'WARN' < 'ERROR'
        ConsoleOutput = true   % 是否输出到命令行
    end
    
    properties (Access = private)
        LevelMap                % 级别权重字典
    end

    % 1. 私有构造函数：禁止外部使用 new Logger() 创建新对象
    methods (Access = private)
        function obj = Logger()
            obj.LevelMap = containers.Map(...
                {'DEBUG', 'INFO', 'WARN', 'WARNING', 'ERROR'}, ...
                [1, 2, 3, 3, 4]);
        end
    end

    % 2. 静态方法：单例模式的核心入口 (对标 Python 的 logging.getLogger)
    methods (Static)
        function obj = getLogger(filename, mode, level, ConsoleOutput)
            persistent instance;
            
            % 如果单例对象还未创建，或者已经被销毁，则新建一个
            if isempty(instance) || ~isvalid(instance)
                instance = Logger();
            end
            
            % 可选参数初始化
            if nargin >= 1 && ~isempty(filename), instance.LogFile = filename; end
            if nargin >= 2 && ~isempty(mode)
                instance.FileMode = mode;
                if strcmp(instance.FileMode, 'w')
                    instance.resetFile();
                end
            end
            if nargin >= 3 && ~isempty(level), instance.Level = level; end
            if nargin >= 4 && ~isempty(ConsoleOutput) 
                instance.ConsoleOutput = ConsoleOutput; 
            end
            obj = instance;
        end
    end

    % 3. 日志打印公共方法 (对标 logger.info / debug / warn / error)
    methods
        function debug(obj, varargin)
            obj.writeLog('DEBUG', varargin{:});
        end

        function info(obj, varargin)
            obj.writeLog('INFO', varargin{:});
        end

        function warn(obj, varargin)
            obj.writeLog('WARN', varargin{:});
        end

        function error(obj, varargin)
            obj.writeLog('ERROR', varargin{:});
        end
    end

    % 4. 内部私有辅助逻辑
    methods (Access = private)
        function resetFile(obj)
            fid = fopen(obj.LogFile, 'w', 'n', 'UTF-8');
            if fid ~= -1, fclose(fid); end
        end

        function writeLog(obj, msgLevel, varargin)
            % 1. 检查日志级别是否符合输出要求
            if obj.getWeight(msgLevel) < obj.getWeight(obj.Level)
                return; % 级别低于当前设置，过滤掉
            end

            % 2. 获取调用者的文件名和行号 (堆栈层级 3 对应实际调用脚本)
            st = dbstack;
            if length(st) >= 3
                pathname = st(3).file;
                lineno = st(3).line;
            else
                pathname = 'command_line';
                lineno = 0;
            end

            % 3. 自动转换并整理所有传入参数
            msgParts = cell(1, length(varargin));
            for i = 1:length(varargin)
                msgParts{i} = obj.parseVariable(varargin{i});
            end
            formattedMsg = strjoin(msgParts, ' ');

            % 4. 拼装日志格式
            asctime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
            logLine = sprintf('%s - %s[line:%d] - %s: %s\n', ...
                asctime, pathname, lineno, upper(msgLevel), formattedMsg);

            % 5. 输出到控制台与文件
            if obj.ConsoleOutput
                fprintf('%s', logLine);
            end
            % fprintf('%s', logLine);
            fid = fopen(obj.LogFile, 'a', 'n', 'UTF-8');
            if fid ~= -1
                fprintf(fid, '%s', logLine);
                fclose(fid);
            end
        end

        function w = getWeight(obj, levelStr)
            levelStr = upper(levelStr);
            if isKey(obj.LevelMap, levelStr)
                w = obj.LevelMap(levelStr);
            else
                w = 2; % 默认重量等于 INFO
            end
        end

        function str = parseVariable(~, val)
            if ischar(val) || isstring(val)
                str = char(val);
            elseif isscalar(val) && (isnumeric(val) || islogical(val))
                str = num2str(val);
            else
                rawStr = evalc('disp(val)');
                lines = splitlines(rawStr);
                trimmedLines = cellfun(@strtrim, lines, 'UniformOutput', false);
                validLines = trimmedLines(~cellfun(@isempty, trimmedLines));
                
                if ~isempty(validLines)
                    indentedLines = cellfun(@(l) ['    ', l], validLines, 'UniformOutput', false);
                    str = ['' newline strjoin(indentedLines, newline)];
                else
                    str = '';
                end
            end
        end
    end
end
