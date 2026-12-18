package com.facebook.share.internal;

import com.facebook.internal.DialogFeature;
import com.facebook.internal.NativeProtocol;

/* JADX INFO: loaded from: classes.dex */
public enum OpenGraphActionDialogFeature implements DialogFeature {
    OG_ACTION_DIALOG(NativeProtocol.PROTOCOL_VERSION_20130618);

    private int minVersion;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static OpenGraphActionDialogFeature[] valuesCustom() {
        OpenGraphActionDialogFeature[] openGraphActionDialogFeatureArrValuesCustom = values();
        int length = openGraphActionDialogFeatureArrValuesCustom.length;
        OpenGraphActionDialogFeature[] openGraphActionDialogFeatureArr = new OpenGraphActionDialogFeature[length];
        System.arraycopy(openGraphActionDialogFeatureArrValuesCustom, 0, openGraphActionDialogFeatureArr, 0, length);
        return openGraphActionDialogFeatureArr;
    }

    OpenGraphActionDialogFeature(int minVersion) {
        this.minVersion = minVersion;
    }

    @Override // com.facebook.internal.DialogFeature
    public String getAction() {
        return NativeProtocol.ACTION_OGACTIONPUBLISH_DIALOG;
    }

    @Override // com.facebook.internal.DialogFeature
    public int getMinVersion() {
        return this.minVersion;
    }
}