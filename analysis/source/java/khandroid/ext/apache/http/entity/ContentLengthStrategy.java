package khandroid.ext.apache.http.entity;

import khandroid.ext.apache.http.HttpException;
import khandroid.ext.apache.http.HttpMessage;

/* JADX INFO: loaded from: classes.dex */
public interface ContentLengthStrategy {
    public static final int CHUNKED = -2;
    public static final int IDENTITY = -1;

    long determineLength(HttpMessage httpMessage) throws HttpException;
}