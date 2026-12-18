package com.vtcmobile.gamesdk.widgets;

import android.content.Context;
import android.util.AttributeSet;
import android.widget.EditText;
import defpackage.po;

/* JADX INFO: loaded from: classes.dex */
public class ScoinEditText extends EditText {
    public ScoinEditText(Context context) {
        super(context);
    }

    public ScoinEditText(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        if (!isInEditMode()) {
            po.a(attributeSet, this);
        }
    }

    public ScoinEditText(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        if (!isInEditMode()) {
            po.a(attributeSet, this);
        }
    }
}