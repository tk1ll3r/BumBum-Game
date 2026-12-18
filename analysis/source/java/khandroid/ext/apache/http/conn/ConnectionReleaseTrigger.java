package khandroid.ext.apache.http.conn;

import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
public interface ConnectionReleaseTrigger {
    void abortConnection() throws IOException;

    void releaseConnection() throws IOException;
}