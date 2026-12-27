package com.cvmatch.api.exception;

public class AnalysisNotFoundException extends RuntimeException {

    public AnalysisNotFoundException() {
        super("Analysis not found.");
    }
}
