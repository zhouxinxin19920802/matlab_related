function log_init(filename, mode)
    % LOG_INIT 对标 Python 的 logging.basicConfig
    if nargin < 1, filename = 'test_log.txt'; end
    if nargin < 2, mode = 'w'; end

    global LOG_CONFIG;
    LOG_CONFIG.filename = filename;

    % 如果是 'w' 模式，在初始化时覆盖/清空旧日志
    if strcmp(mode, 'w')
        fid = fopen(filename, 'w', 'n', 'UTF-8');
        if fid ~= -1, fclose(fid); end
    end
end