package com.cvmatch.api.exception;

public class InvalidResetCodeException extends RuntimeException {

    public InvalidResetCodeException() {
        super("Invalid or expired code.");
    }
}
