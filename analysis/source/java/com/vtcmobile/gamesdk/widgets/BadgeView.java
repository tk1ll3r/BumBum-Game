package com.vtcmobile.gamesdk.widgets;

import android.R;
import android.content.Context;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.ShapeDrawable;
import android.graphics.drawable.shapes.RoundRectShape;
import android.util.AttributeSet;
import android.util.TypedValue;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.view.animation.AccelerateInterpolator;
import android.view.animation.AlphaAnimation;
import android.view.animation.Animation;
import android.view.animation.DecelerateInterpolator;
import android.widget.FrameLayout;
import android.widget.TabWidget;
import android.widget.TextView;

/* JADX INFO: loaded from: classes.dex */
public class BadgeView extends TextView {
    private static final int a = Color.parseColor("#CCFF0000");
    private static Animation b;
    private static Animation c;
    private Context d;
    private View e;
    private int f;
    private int g;
    private int h;
    private int i;
    private boolean j;
    private ShapeDrawable k;
    private int l;

    public BadgeView(Context context) {
        this(context, null, R.attr.textViewStyle);
    }

    public BadgeView(Context context, AttributeSet attributeSet) {
        this(context, attributeSet, R.attr.textViewStyle);
    }

    public BadgeView(Context context, View view) {
        this(context, null, R.attr.textViewStyle, view, 0);
    }

    public BadgeView(Context context, AttributeSet attributeSet, int i) {
        this(context, attributeSet, i, null, 0);
    }

    private BadgeView(Context context, AttributeSet attributeSet, int i, View view, int i2) {
        super(context, attributeSet, i);
        this.d = context;
        this.e = view;
        this.l = 0;
        this.f = 2;
        this.g = b(5);
        this.h = this.g;
        this.i = a;
        setTypeface(Typeface.DEFAULT_BOLD);
        int iB = b(5);
        setPadding(iB, 0, iB, 0);
        setTextColor(-1);
        AlphaAnimation alphaAnimation = new AlphaAnimation(0.0f, 1.0f);
        b = alphaAnimation;
        alphaAnimation.setInterpolator(new DecelerateInterpolator());
        b.setDuration(200L);
        AlphaAnimation alphaAnimation2 = new AlphaAnimation(1.0f, 0.0f);
        c = alphaAnimation2;
        alphaAnimation2.setInterpolator(new AccelerateInterpolator());
        c.setDuration(200L);
        this.j = false;
        if (this.e != null) {
            View view2 = this.e;
            ViewGroup.LayoutParams layoutParams = view2.getLayoutParams();
            ViewParent parent = view2.getParent();
            FrameLayout frameLayout = new FrameLayout(this.d);
            if (view2 instanceof TabWidget) {
                View childTabViewAt = ((TabWidget) view2).getChildTabViewAt(this.l);
                this.e = childTabViewAt;
                ((ViewGroup) childTabViewAt).addView(frameLayout, new ViewGroup.LayoutParams(-1, -1));
                setVisibility(8);
                frameLayout.addView(this);
                return;
            }
            ViewGroup viewGroup = (ViewGroup) parent;
            int iIndexOfChild = viewGroup.indexOfChild(view2);
            viewGroup.removeView(view2);
            viewGroup.addView(frameLayout, iIndexOfChild, layoutParams);
            frameLayout.addView(view2);
            setVisibility(8);
            frameLayout.addView(this);
            viewGroup.invalidate();
            return;
        }
        a();
    }

    public final int a(int i) {
        int i2;
        CharSequence text = getText();
        if (text != null) {
            try {
                i2 = Integer.parseInt(text.toString());
            } catch (NumberFormatException e) {
                i2 = 0;
            }
        } else {
            i2 = 0;
        }
        int i3 = i2 + i;
        if (i3 > 0) {
            setText(String.valueOf(i3));
        } else {
            setVisibility(8);
            this.j = false;
        }
        return i3;
    }

    private ShapeDrawable b() {
        int iB = b(8);
        ShapeDrawable shapeDrawable = new ShapeDrawable(new RoundRectShape(new float[]{iB, iB, iB, iB, iB, iB, iB, iB}, null, null));
        shapeDrawable.getPaint().setColor(this.i);
        return shapeDrawable;
    }

    @Override // android.view.View
    public boolean isShown() {
        return this.j;
    }

    public void setBadgePosition(int i) {
        this.f = i;
    }

    public void setBadgeMargin(int i) {
        this.g = i;
        this.h = i;
    }

    public void setBadgeMargin(int i, int i2) {
        this.g = i;
        this.h = i2;
    }

    public void setBadgeBackgroundColor(int i) {
        this.i = i;
        this.k = b();
    }

    private int b(int i) {
        return (int) TypedValue.applyDimension(1, i, getResources().getDisplayMetrics());
    }

    public final void a() {
        if (getBackground() == null) {
            if (this.k == null) {
                this.k = b();
            }
            setBackgroundDrawable(this.k);
        }
        FrameLayout.LayoutParams layoutParams = new FrameLayout.LayoutParams(-2, -2);
        switch (this.f) {
            case 1:
                layoutParams.gravity = 51;
                layoutParams.setMargins(this.g, this.h, 0, 0);
                break;
            case 2:
                layoutParams.gravity = 53;
                layoutParams.setMargins(0, this.h, this.g, 0);
                break;
            case 3:
                layoutParams.gravity = 83;
                layoutParams.setMargins(this.g, 0, 0, this.h);
                break;
            case 4:
                layoutParams.gravity = 85;
                layoutParams.setMargins(0, 0, this.g, this.h);
                break;
            case 5:
                layoutParams.gravity = 17;
                layoutParams.setMargins(0, 0, 0, 0);
                break;
        }
        setLayoutParams(layoutParams);
        setVisibility(0);
        this.j = true;
    }
}