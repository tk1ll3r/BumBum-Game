package khandroid.ext.apache.http.impl.cookie;

import java.io.Serializable;
import java.util.Date;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.cookie.ClientCookie;
import khandroid.ext.apache.http.cookie.SetCookie;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class BasicClientCookie implements SetCookie, ClientCookie, Cloneable, Serializable {
    private static final long serialVersionUID = -3869795591041535538L;
    private Map<String, String> attribs;
    private String cookieComment;
    private String cookieDomain;
    private Date cookieExpiryDate;
    private String cookiePath;
    private int cookieVersion;
    private boolean isSecure;
    private final String name;
    private String value;

    public BasicClientCookie(String name, String value) {
        if (name == null) {
            throw new IllegalArgumentException("Name may not be null");
        }
        this.name = name;
        this.attribs = new HashMap();
        this.value = value;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public String getName() {
        return this.name;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public String getValue() {
        return this.value;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie
    public void setValue(String value) {
        this.value = value;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public String getComment() {
        return this.cookieComment;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie
    public void setComment(String comment) {
        this.cookieComment = comment;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public String getCommentURL() {
        return null;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public Date getExpiryDate() {
        return this.cookieExpiryDate;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie
    public void setExpiryDate(Date expiryDate) {
        this.cookieExpiryDate = expiryDate;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public boolean isPersistent() {
        return this.cookieExpiryDate != null;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public String getDomain() {
        return this.cookieDomain;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie
    public void setDomain(String domain) {
        if (domain != null) {
            this.cookieDomain = domain.toLowerCase(Locale.ENGLISH);
        } else {
            this.cookieDomain = null;
        }
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public String getPath() {
        return this.cookiePath;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie
    public void setPath(String path) {
        this.cookiePath = path;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public boolean isSecure() {
        return this.isSecure;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie
    public void setSecure(boolean secure) {
        this.isSecure = secure;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public int[] getPorts() {
        return null;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public int getVersion() {
        return this.cookieVersion;
    }

    @Override // khandroid.ext.apache.http.cookie.SetCookie
    public void setVersion(int version) {
        this.cookieVersion = version;
    }

    @Override // khandroid.ext.apache.http.cookie.Cookie
    public boolean isExpired(Date date) {
        if (date == null) {
            throw new IllegalArgumentException("Date may not be null");
        }
        return this.cookieExpiryDate != null && this.cookieExpiryDate.getTime() <= date.getTime();
    }

    public void setAttribute(String name, String value) {
        this.attribs.put(name, value);
    }

    @Override // khandroid.ext.apache.http.cookie.ClientCookie
    public String getAttribute(String name) {
        return this.attribs.get(name);
    }

    @Override // khandroid.ext.apache.http.cookie.ClientCookie
    public boolean containsAttribute(String name) {
        return this.attribs.get(name) != null;
    }

    public Object clone() throws CloneNotSupportedException {
        BasicClientCookie clone = (BasicClientCookie) super.clone();
        clone.attribs = new HashMap(this.attribs);
        return clone;
    }

    public String toString() {
        return "[version: " + Integer.toString(this.cookieVersion) + "][name: " + this.name + "][value: " + this.value + "][domain: " + this.cookieDomain + "][path: " + this.cookiePath + "][expiry: " + this.cookieExpiryDate + "]";
    }
}