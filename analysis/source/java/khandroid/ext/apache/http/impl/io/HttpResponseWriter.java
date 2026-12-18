package khandroid.ext.apache.http.impl.io;

import java.io.IOException;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.io.SessionOutputBuffer;
import khandroid.ext.apache.http.message.LineFormatter;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class HttpResponseWriter extends AbstractMessageWriter<HttpResponse> {
    public HttpResponseWriter(SessionOutputBuffer buffer, LineFormatter formatter, HttpParams params) {
        super(buffer, formatter, params);
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // khandroid.ext.apache.http.impl.io.AbstractMessageWriter
    public void writeHeadLine(HttpResponse message) throws IOException {
        this.lineFormatter.formatStatusLine(this.lineBuf, message.getStatusLine());
        this.sessionBuffer.writeLine(this.lineBuf);
    }
}