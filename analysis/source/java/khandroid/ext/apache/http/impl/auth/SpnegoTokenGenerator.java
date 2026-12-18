package khandroid.ext.apache.http.impl.auth;

import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
@Deprecated
public interface SpnegoTokenGenerator {
    byte[] generateSpnegoDERObject(byte[] bArr) throws IOException;
}