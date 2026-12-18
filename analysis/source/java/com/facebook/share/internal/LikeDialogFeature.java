package com.facebook.share.internal;

import com.facebook.internal.DialogFeature;
import com.facebook.internal.NativeProtocol;

/* JADX INFO: loaded from: classes.dex */
public enum LikeDialogFeature implements DialogFeature {
    LIKE_DIALOG(NativeProtocol.PROTOCOL_VERSION_20140701);

    private int minVersion;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static LikeDialogFeature[] valuesCustom() {
        LikeDialogFeature[] likeDialogFeatureArrValuesCustom = values();
        int length = likeDialogFeatureArrValuesCustom.length;
        LikeDialogFeature[] likeDialogFeatureArr = new LikeDialogFeature[length];
        System.arraycopy(likeDialogFeatureArrValuesCustom, 0, likeDialogFeatureArr, 0, length);
        return likeDialogFeatureArr;
    }

    LikeDialogFeature(int minVersion) {
        this.minVersion = minVersion;
    }

    @Override // com.facebook.internal.DialogFeature
    public String getAction() {
        return NativeProtocol.ACTION_LIKE_DIALOG;
    }

    @Override // com.facebook.internal.DialogFeature
    public int getMinVersion() {
        return this.minVersion;
    }
}