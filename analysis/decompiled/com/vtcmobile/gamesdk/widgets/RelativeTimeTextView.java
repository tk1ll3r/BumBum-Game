package com.vtcmobile.gamesdk.widgets;

import android.content.Context;
import android.content.res.TypedArray;
import android.os.Handler;
import android.os.Parcelable;
import android.text.format.DateUtils;
import android.util.AttributeSet;
import android.view.View;
import android.widget.TextView;
import com.vtcmobile.gamesdk.R;
import defpackage.ra;
import defpackage.rc;

/* JADX INFO: loaded from: classes.dex */
public class RelativeTimeTextView extends TextView {
    private long a;
    private String b;
    private String c;
    private String d;
    private Handler e;
    private rc f;
    private boolean g;

    public RelativeTimeTextView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.e = new Handler();
        this.g = false;
        a(context, attributeSet);
    }

    public RelativeTimeTextView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.e = new Handler();
        this.g = false;
        a(context, attributeSet);
    }

    private void a(Context context, AttributeSet attributeSet) {
        TypedArray typedArrayObtainStyledAttributes = context.getTheme().obtainStyledAttributes(attributeSet, R.styleable.RelativeTimeTextView, 0, 0);
        try {
            this.b = typedArrayObtainStyledAttributes.getString(R.styleable.RelativeTimeTextView_reference_time);
            this.c = typedArrayObtainStyledAttributes.getString(R.styleable.RelativeTimeTextView_relative_time_prefix);
            this.d = typedArrayObtainStyledAttributes.getString(R.styleable.RelativeTimeTextView_relative_time_suffix);
            this.c = this.c == null ? "" : this.c;
            this.d = this.d == null ? "" : this.d;
            typedArrayObtainStyledAttributes.recycle();
            try {
                this.a = Long.valueOf(this.b).longValue();
            } catch (NumberFormatException e) {
                this.a = -1L;
            }
            setReferenceTime(this.a);
        } catch (Throwable th) {
            typedArrayObtainStyledAttributes.recycle();
            throw th;
        }
    }

    public void setPrefix(String str) {
        this.c = str;
        a();
    }

    public void setSuffix(String str) {
        this.d = str;
        a();
    }

    public void setReferenceTime(long j) {
        this.a = j;
        c();
        this.f = new rc(this, this.a);
        b();
        a();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a() {
        Object relativeTimeSpanString;
        if (this.a != -1) {
            StringBuilder sb = new StringBuilder(String.valueOf(this.c));
            long jCurrentTimeMillis = System.currentTimeMillis();
            long j = jCurrentTimeMillis - this.a;
            if (j >= 0 && j <= 1000) {
                relativeTimeSpanString = getResources().getString(R.string.just_now);
            } else {
                relativeTimeSpanString = DateUtils.getRelativeTimeSpanString(this.a, jCurrentTimeMillis, 1000L, 262144);
            }
            setText(sb.append(relativeTimeSpanString).append(this.d).toString());
        }
    }

    @Override // android.widget.TextView, android.view.View
    protected void onAttachedToWindow() {
        super.onAttachedToWindow();
        b();
    }

    @Override // android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
        c();
    }

    @Override // android.widget.TextView, android.view.View
    protected void onVisibilityChanged(View view, int i) {
        super.onVisibilityChanged(view, i);
        if (i == 8 || i == 4) {
            c();
        } else {
            b();
        }
    }

    private void b() {
        this.e.post(this.f);
        this.g = true;
    }

    private void c() {
        if (this.g) {
            this.e.removeCallbacks(this.f);
            this.g = false;
        }
    }

    @Override // android.widget.TextView, android.view.View
    public Parcelable onSaveInstanceState() {
        ra raVar = new ra(super.onSaveInstanceState());
        raVar.a = this.a;
        return raVar;
    }

    @Override // android.widget.TextView, android.view.View
    public void onRestoreInstanceState(Parcelable parcelable) {
        if (!(parcelable instanceof ra)) {
            super.onRestoreInstanceState(parcelable);
            return;
        }
        ra raVar = (ra) parcelable;
        this.a = raVar.a;
        super.onRestoreInstanceState(raVar.getSuperState());
    }
}