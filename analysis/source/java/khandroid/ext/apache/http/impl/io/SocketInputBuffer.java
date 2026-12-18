package khandroid.ext.apache.http.impl.io;

import java.io.IOException;
import java.net.Socket;
import java.net.SocketTimeoutException;
import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.io.EofSensor;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class SocketInputBuffer extends AbstractSessionInputBuffer implements EofSensor {
    private boolean eof;
    private final Socket socket;

    public SocketInputBuffer(Socket socket, int buffersize, HttpParams params) throws IOException {
        if (socket == null) {
            throw new IllegalArgumentException("Socket may not be null");
        }
        this.socket = socket;
        this.eof = false;
        buffersize = buffersize < 0 ? socket.getReceiveBufferSize() : buffersize;
        init(socket.getInputStream(), buffersize < 1024 ? 1024 : buffersize, params);
    }

    @Override // khandroid.ext.apache.http.impl.io.AbstractSessionInputBuffer
    protected int fillBuffer() throws IOException {
        int i = super.fillBuffer();
        this.eof = i == -1;
        return i;
    }

    @Override // khandroid.ext.apache.http.io.SessionInputBuffer
    public boolean isDataAvailable(int timeout) throws IOException {
        boolean result = hasBufferedData();
        if (!result) {
            int oldtimeout = this.socket.getSoTimeout();
            try {
                try {
                    this.socket.setSoTimeout(timeout);
                    fillBuffer();
                    result = hasBufferedData();
                    this.socket.setSoTimeout(oldtimeout);
                } catch (SocketTimeoutException ex) {
                    throw ex;
                }
            } catch (Throwable th) {
                this.socket.setSoTimeout(oldtimeout);
                throw th;
            }
        }
        return result;
    }

    @Override // khandroid.ext.apache.http.io.EofSensor
    public boolean isEof() {
        return this.eof;
    }
}