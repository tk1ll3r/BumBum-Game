package khandroid.ext.apache.http.impl.conn;

import java.io.IOException;
import khandroid.ext.apache.http.HttpException;
import khandroid.ext.apache.http.HttpMessage;
import khandroid.ext.apache.http.HttpResponseFactory;
import khandroid.ext.apache.http.NoHttpResponseException;
import khandroid.ext.apache.http.ProtocolException;
import khandroid.ext.apache.http.StatusLine;
import khandroid.ext.apache.http.androidextra.HttpClientAndroidLog;
import khandroid.ext.apache.http.annotation.ThreadSafe;
import khandroid.ext.apache.http.impl.io.AbstractMessageParser;
import khandroid.ext.apache.http.io.SessionInputBuffer;
import khandroid.ext.apache.http.message.LineParser;
import khandroid.ext.apache.http.message.ParserCursor;
import khandroid.ext.apache.http.params.HttpParams;
import khandroid.ext.apache.http.util.CharArrayBuffer;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
public class DefaultResponseParser extends AbstractMessageParser<HttpMessage> {
    private final CharArrayBuffer lineBuf;
    public HttpClientAndroidLog log;
    private final int maxGarbageLines;
    private final HttpResponseFactory responseFactory;

    public DefaultResponseParser(SessionInputBuffer buffer, LineParser parser, HttpResponseFactory responseFactory, HttpParams params) {
        super(buffer, parser, params);
        this.log = new HttpClientAndroidLog(getClass());
        if (responseFactory == null) {
            throw new IllegalArgumentException("Response factory may not be null");
        }
        this.responseFactory = responseFactory;
        this.lineBuf = new CharArrayBuffer(128);
        this.maxGarbageLines = getMaxGarbageLines(params);
    }

    protected int getMaxGarbageLines(HttpParams params) {
        return params.getIntParameter("http.connection.max-status-line-garbage", Integer.MAX_VALUE);
    }

    @Override // khandroid.ext.apache.http.impl.io.AbstractMessageParser
    protected HttpMessage parseHead(SessionInputBuffer sessionBuffer) throws HttpException, IOException {
        int count = 0;
        while (true) {
            this.lineBuf.clear();
            int i = sessionBuffer.readLine(this.lineBuf);
            if (i == -1 && count == 0) {
                throw new NoHttpResponseException("The target server failed to respond");
            }
            ParserCursor cursor = new ParserCursor(0, this.lineBuf.length());
            if (!this.lineParser.hasProtocolVersion(this.lineBuf, cursor)) {
                if (i == -1 || count >= this.maxGarbageLines) {
                    throw new ProtocolException("The server failed to respond with a valid HTTP response");
                }
                if (this.log.isDebugEnabled()) {
                    this.log.debug("Garbage in response: " + this.lineBuf.toString());
                }
                count++;
            } else {
                StatusLine statusline = this.lineParser.parseStatusLine(this.lineBuf, cursor);
                return this.responseFactory.newHttpResponse(statusline, null);
            }
        }
    }
}