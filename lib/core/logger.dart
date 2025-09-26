void logInfo(Object msg) => print('[INFO] $msg');
void logWarn(Object msg) => print('[WARN] $msg');
void logError(Object msg, [Object? e]) => print('[ERROR] $msg ${e ?? ''}');
