package com.vtcmobile.gamesdk.widgets;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.widget.TextView;
import defpackage.po;
import defpackage.qo;

/* JADX INFO: loaded from: classes.dex */
public class ScoinTextView extends TextView {
    private qo a;
    private Drawable b;

    public ScoinTextView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.b = getCompoundDrawables()[2];
        if (!isInEditMode()) {
            po.a(attributeSet, this);
        }
    }

    public ScoinTextView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.b = getCompoundDrawables()[2];
        if (!isInEditMode()) {
            po.a(attributeSet, this);
        }
    }

    public ScoinTextView(Context context) {
        super(context);
        this.b = getCompoundDrawables()[2];
    }

    public void setListener(qo qoVar) {
        this.a = qoVar;
    }

    public void setActionIconId(int i) {
        this.b = getCompoundDrawables()[2];
        Drawable[] compoundDrawables = getCompoundDrawables();
        setCompoundDrawablesWithIntrinsicBounds(compoundDrawables[0], compoundDrawables[1], getResources().getDrawable(i), compoundDrawables[3]);
    }

    @Override // android.view.View
    public boolean dispatchTouchEvent(MotionEvent motionEvent) {
        if (getCompoundDrawables()[2] != null) {
            if (motionEvent.getX() > ((float) ((getWidth() - getPaddingRight()) - this.b.getIntrinsicWidth()))) {
                if (motionEvent.getAction() != 1 || this.a == null) {
                    return true;
                }
                this.a.a(this);
                return true;
            }
        }
        return super.dispatchTouchEvent(motionEvent);
    }
}