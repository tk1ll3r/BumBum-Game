package defpackage;

import android.view.View;
import android.view.animation.Animation;
import android.view.animation.Transformation;
import android.widget.LinearLayout;

/* JADX INFO: loaded from: classes.dex */
public final class qp extends Animation {
    private View a;
    private LinearLayout.LayoutParams b;
    private int c;
    private int d;
    private boolean e;
    private boolean f = false;
    private qq g;

    public qp(View view, int i, qq qqVar) {
        this.e = false;
        setDuration(300L);
        this.a = view;
        this.g = qqVar;
        this.b = (LinearLayout.LayoutParams) view.getLayoutParams();
        this.e = view.getVisibility() == 0;
        this.c = this.b.bottomMargin;
        this.d = this.c == 0 ? 0 - view.getHeight() : 0;
        view.setVisibility(0);
    }

    @Override // android.view.animation.Animation
    protected final void applyTransformation(float f, Transformation transformation) {
        super.applyTransformation(f, transformation);
        if (f < 1.0f) {
            this.b.bottomMargin = this.c + ((int) ((this.d - this.c) * f));
            this.a.requestLayout();
        } else if (!this.f) {
            this.b.bottomMargin = this.d;
            this.a.requestLayout();
            if (this.e) {
                this.a.setVisibility(8);
            }
            this.f = true;
            if (this.g != null) {
                this.g.a();
            }
        }
    }
}