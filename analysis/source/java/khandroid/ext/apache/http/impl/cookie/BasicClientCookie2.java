package khandroid.ext.apache.http.impl.cookie;

import java.io.Serializable;
import java.util.Date;
import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.cookie.SetCookie2;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class BasicClientCookie2 extends BasicClientCookie implements SetCookie2, Serializable {
    private static final long serialVersionUID = -7744598295706617057L;
    private String commentURL;
    private boolean discard;
    private int[] ports;

    public BasicClientCookie2(String name, String value) {
        super(name, value);
    }

    @Override // khandroid.ext.apache.http.impl.cookie.BasicClientCookie, khandroid.ext.apache.http.cookie.Cookie
    public int[] getPorts() {
        return this.ports;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie2
    public void setPorts(int[] ports) {
        this.ports = ports;
    }

    @Override // khandroid.ext.apache.http.impl.cookie.BasicClientCookie, khandroid.ext.apache.http.cookie.Cookie
    public String getCommentURL() {
        return this.commentURL;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie2
    public void setCommentURL(String commentURL) {
        this.commentURL = commentURL;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie2
    public void setDiscard(boolean discard) {
        this.discard = discard;
    }

    @Override // khandroid.ext.apache.http.impl.cookie.BasicClientCookie, khandroid.ext.apache.http.cookie.Cookie
    public boolean isPersistent() {
        return !this.discard && super.isPersistent();
    }

    @Override // khandroid.ext.apache.http.impl.cookie.BasicClientCookie, khandroid.ext.apache.http.cookie.Cookie
    public boolean isExpired(Date date) {
        return this.discard || super.isExpired(date);
    }

    @Override // khandroid.ext.apache.http.impl.cookie.BasicClientCookie
    public Object clone() throws CloneNotSupportedException {
        BasicClientCookie2 clone = (BasicClientCookie2) super.clone();
        if (this.ports != null) {
            clone.ports = (int[]) this.ports.clone();
        }
        return clone;
    }
}