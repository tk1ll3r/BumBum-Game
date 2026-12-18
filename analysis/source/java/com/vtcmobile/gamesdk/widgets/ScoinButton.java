package com.vtcmobile.gamesdk.widgets;

import android.content.Context;
import android.content.res.TypedArray;
import android.util.AttributeSet;
import android.widget.Button;
import com.vtcmobile.gamesdk.R;
import defpackage.po;
import defpackage.rd;

/* JADX INFO: loaded from: classes.dex */
public class ScoinButton extends Button {
    public ScoinButton(Context context) {
        super(context);
    }

    public ScoinButton(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        TypedArray typedArrayObtainStyledAttributes = context.obtainStyledAttributes(attributeSet, R.styleable.ScoinButton, i, 0);
        boolean z = typedArrayObtainStyledAttributes.getBoolean(R.styleable.ScoinButton_textUpperAll, false);
        typedArrayObtainStyledAttributes.recycle();
        if (z) {
            setTransformationMethod(new rd(context));
        }
        if (!isInEditMode()) {
            po.a(attributeSet, this);
        }
    }

    public ScoinButton(Context context, AttributeSet attributeSet) {
        this(context, attributeSet, 0);
        if (!isInEditMode()) {
            po.a(attributeSet, this);
        }
    }
}