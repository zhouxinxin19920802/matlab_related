

% clear; clc;
% log_init('test_log.txt', 'w'); % 类似 Python 的 logging.basicConfig(filename=..., filemode='w')
% 
% log_msg('INFO', 'ls:', 5);
% log_msg('INFO', 8);
% a=[1,2,3;
%    4,5,6;
%    7,8,9];
% log_msg('INFO1', "a:",a);

clear; clc;

% 1. 在脚本开头获取单例（并可配置文件名、模式、最低输出级别）
% 格式: Logger.getLogger(日志文件名, 文件模式, 最低输出级别)
logger = Logger.getLogger('test_log1.txt', 'w', 'INFO');

% 2. 打印不同级别的日志
logger.info('这条 DEBUG 日志不会被输出，因为当前级别是 INFO');

logger.info('ls:', 5);
logger.info(8);

a = [1,2,3; 4,5,6; 7,8,9];


logger.info("a:",a);

logger.warn('这是一个警告！');
logger.error('这是一个错误！');

% 3. 测试单例特性：在子函数或其他文件调用 Logger.getLogger()，拿到的都是同一个配置
my_sub_function();

function my_sub_function()
    % 子函数中无需再配置文件名和模式，自动继承全局同一个单例！
    log = Logger.getLogger();
    log.info('这是来自子函数的日志');
end


