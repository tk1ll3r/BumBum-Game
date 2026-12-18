package khandroid.ext.apache.http.impl.auth;

import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.auth.AuthenticationException;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class NTLMEngineException extends AuthenticationException {
    private static final long serialVersionUID = 6027981323731768824L;

    public NTLMEngineException() {
    }

    public NTLMEngineException(String message) {
        super(message);
    }

    public NTLMEngineException(String message, Throwable cause) {
        super(message, cause);
    }
}