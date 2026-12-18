package com.facebook.internal;

/* JADX INFO: loaded from: classes.dex */
public enum LoginAuthorizationType {
    READ,
    PUBLISH;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static LoginAuthorizationType[] valuesCustom() {
        LoginAuthorizationType[] loginAuthorizationTypeArrValuesCustom = values();
        int length = loginAuthorizationTypeArrValuesCustom.length;
        LoginAuthorizationType[] loginAuthorizationTypeArr = new LoginAuthorizationType[length];
        System.arraycopy(loginAuthorizationTypeArrValuesCustom, 0, loginAuthorizationTypeArr, 0, length);
        return loginAuthorizationTypeArr;
    }
}