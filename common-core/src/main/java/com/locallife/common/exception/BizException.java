package com.locallife.common.exception;

/**
 * 业务异常基类，携带明确错误码供全局异常处理器统一输出。
 */
public class BizException extends RuntimeException {

    private final int code;

    public BizException(int code, String message) {
        super(message);
        this.code = code;
    }

    public int getCode() {
        return code;
    }
}
