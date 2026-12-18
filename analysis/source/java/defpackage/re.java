package defpackage;

import android.graphics.drawable.Drawable;
import android.widget.ImageView;

/* JADX INFO: loaded from: classes.dex */
public final class re {
    final ql a;
    final int b;
    final int c;
    final int d;
    final boolean e;
    final int f;
    final int g;
    final int h;
    final int i;
    final int j;
    final int k;
    final int l;
    final Drawable m;
    final int n;
    final ImageView.ScaleType o;
    final int p;
    final int q;
    final float r;
    final float s;
    final float t;
    final int u;
    final int v;
    final int w;

    static {
        rf rfVar = new rf();
        rfVar.b = -48060;
        rfVar.a();
        rf rfVar2 = new rf();
        rfVar2.b = -6697984;
        rfVar2.a();
        rf rfVar3 = new rf();
        rfVar3.b = -13388315;
        rfVar3.a();
    }

    private re(rf rfVar) {
        this.a = rfVar.a;
        this.b = rfVar.c;
        this.c = 0;
        this.e = false;
        this.f = rfVar.d;
        this.g = rfVar.e;
        this.h = rfVar.f;
        this.i = 0;
        this.j = rfVar.g;
        this.k = 0;
        this.l = rfVar.h;
        this.m = null;
        this.p = 0;
        this.q = 0;
        this.r = 0.0f;
        this.t = 0.0f;
        this.s = 0.0f;
        this.u = 0;
        this.n = 0;
        this.o = rfVar.i;
        this.v = rfVar.j;
        this.w = 0;
        this.d = rfVar.b;
    }

    /* synthetic */ re(rf rfVar, byte b) {
        this(rfVar);
    }

    public final String toString() {
        return "Style{configuration=" + this.a + ", backgroundColorResourceId=" + this.b + ", backgroundDrawableResourceId=" + this.c + ", backgroundColorValue=" + this.d + ", isTileEnabled=" + this.e + ", textColorResourceId=" + this.f + ", textColorValue=" + this.g + ", heightInPixels=" + this.h + ", heightDimensionResId=" + this.i + ", widthInPixels=" + this.j + ", widthDimensionResId=" + this.k + ", gravity=" + this.l + ", imageDrawable=" + this.m + ", imageResId=" + this.n + ", imageScaleType=" + this.o + ", textSize=" + this.p + ", textShadowColorResId=" + this.q + ", textShadowRadius=" + this.r + ", textShadowDy=" + this.s + ", textShadowDx=" + this.t + ", textAppearanceResId=" + this.u + ", paddingInPixels=" + this.v + ", paddingDimensionResId=" + this.w + '}';
    }
}