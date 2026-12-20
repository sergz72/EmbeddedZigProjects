const MAX_SYSTEM_EXCEPTION_NUM = 12;
const ExceptionHandler = *const fn(mcause: usize, sp: usize) void;

var exception_handlers = [MAX_SYSTEM_EXCEPTION_NUM]ExceptionHandler{
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler,
    defaultExceptionHandler
};
var nmi_handler: ExceptionHandler = defaultExceptionHandler;

fn defaultExceptionHandler(mcause: usize, sp: usize) void {
    _ = mcause;
    _ = sp;
    while (true) {
        asm volatile ("wfi");
    }
}

export fn core_exception_handler(mcause: usize, sp: usize) callconv(.c) void {
    @setRuntimeSafety(false);
    const excn = mcause & 0xFFF;
    if (excn < MAX_SYSTEM_EXCEPTION_NUM) {
        const handler = exception_handlers[excn];
        handler(mcause, sp);
    } else if (excn == 0xFFF) {
        nmi_handler(mcause, sp);
    } else {
        defaultExceptionHandler(mcause, sp);
    }
}
