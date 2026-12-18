package com.vtcmobile.gamesdk.widgets;

import android.content.Context;
import android.util.AttributeSet;
import android.widget.CheckedTextView;
import defpackage.po;

/* JADX INFO: loaded from: classes.dex */
public class ScoinCheckedTextView extends CheckedTextView {
    public ScoinCheckedTextView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        if (!isInEditMode()) {
            po.a(attributeSet, this);
        }
    }

    public ScoinCheckedTextView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        if (!isInEditMode()) {
            po.a(attributeSet, this);
        }
    }

    public ScoinCheckedTextView(Context context) {
        super(context);
    }
}