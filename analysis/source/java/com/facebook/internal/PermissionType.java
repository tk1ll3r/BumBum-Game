package com.facebook.internal;

/* JADX INFO: loaded from: classes.dex */
public enum PermissionType {
    READ,
    PUBLISH;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static PermissionType[] valuesCustom() {
        PermissionType[] permissionTypeArrValuesCustom = values();
        int length = permissionTypeArrValuesCustom.length;
        PermissionType[] permissionTypeArr = new PermissionType[length];
        System.arraycopy(permissionTypeArrValuesCustom, 0, permissionTypeArr, 0, length);
        return permissionTypeArr;
    }
}