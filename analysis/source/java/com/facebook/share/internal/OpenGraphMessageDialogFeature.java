package com.facebook.share.internal;

import com.facebook.internal.DialogFeature;
import com.facebook.internal.NativeProtocol;

/* JADX INFO: loaded from: classes.dex */
public enum OpenGraphMessageDialogFeature implements DialogFeature {
    OG_MESSAGE_DIALOG(NativeProtocol.PROTOCOL_VERSION_20140204);

    private int minVersion;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static OpenGraphMessageDialogFeature[] valuesCustom() {
        OpenGraphMessageDialogFeature[] openGraphMessageDialogFeatureArrValuesCustom = values();
        int length = openGraphMessageDialogFeatureArrValuesCustom.length;
        OpenGraphMessageDialogFeature[] openGraphMessageDialogFeatureArr = new OpenGraphMessageDialogFeature[length];
        System.arraycopy(openGraphMessageDialogFeatureArrValuesCustom, 0, openGraphMessageDialogFeatureArr, 0, length);
        return openGraphMessageDialogFeatureArr;
    }

    OpenGraphMessageDialogFeature(int minVersion) {
        this.minVersion = minVersion;
    }

    @Override // com.facebook.internal.DialogFeature
    public String getAction() {
        return NativeProtocol.ACTION_OGMESSAGEPUBLISH_DIALOG;
    }

    @Override // com.facebook.internal.DialogFeature
    public int getMinVersion() {
        return this.minVersion;
    }
}