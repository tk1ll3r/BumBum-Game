package com.vtcmobile.gamesdk.widgets;

import android.content.Context;
import android.content.res.TypedArray;
import android.graphics.Bitmap;
import android.graphics.BitmapShader;
import android.graphics.Canvas;
import android.graphics.ColorFilter;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.net.Uri;
import android.support.annotation.ColorRes;
import android.support.annotation.DrawableRes;
import android.support.v4.view.ViewCompat;
import android.util.AttributeSet;
import android.widget.ImageView;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
public class CircularImageView extends ImageView {
    private static final ImageView.ScaleType a = ImageView.ScaleType.CENTER_CROP;
    private static final Bitmap.Config b = Bitmap.Config.ARGB_8888;
    private final RectF c;
    private final RectF d;
    private final Matrix e;
    private final Paint f;
    private final Paint g;
    private int h;
    private int i;
    private Bitmap j;
    private BitmapShader k;
    private int l;
    private int m;
    private float n;
    private float o;
    private ColorFilter p;
    private boolean q;
    private boolean r;
    private boolean s;

    public CircularImageView(Context context) {
        super(context);
        this.c = new RectF();
        this.d = new RectF();
        this.e = new Matrix();
        this.f = new Paint();
        this.g = new Paint();
        this.h = ViewCompat.MEASURED_STATE_MASK;
        this.i = 0;
        a();
    }

    public CircularImageView(Context context, AttributeSet attributeSet) {
        this(context, attributeSet, 0);
    }

    public CircularImageView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.c = new RectF();
        this.d = new RectF();
        this.e = new Matrix();
        this.f = new Paint();
        this.g = new Paint();
        this.h = ViewCompat.MEASURED_STATE_MASK;
        this.i = 0;
        TypedArray typedArrayObtainStyledAttributes = context.obtainStyledAttributes(attributeSet, R.styleable.CircularImageView, i, 0);
        this.i = typedArrayObtainStyledAttributes.getDimensionPixelSize(R.styleable.CircularImageView_border_width, 0);
        this.h = typedArrayObtainStyledAttributes.getColor(R.styleable.CircularImageView_border_color, ViewCompat.MEASURED_STATE_MASK);
        this.s = typedArrayObtainStyledAttributes.getBoolean(R.styleable.CircularImageView_border_overlay, false);
        typedArrayObtainStyledAttributes.recycle();
        a();
    }

    private void a() {
        super.setScaleType(a);
        this.q = true;
        if (this.r) {
            b();
            this.r = false;
        }
    }

    @Override // android.widget.ImageView
    public ImageView.ScaleType getScaleType() {
        return a;
    }

    @Override // android.widget.ImageView
    public void setScaleType(ImageView.ScaleType scaleType) {
        if (scaleType != a) {
            throw new IllegalArgumentException(String.format("ScaleType %s not supported.", scaleType));
        }
    }

    @Override // android.widget.ImageView
    public void setAdjustViewBounds(boolean z) {
        if (z) {
            throw new IllegalArgumentException("adjustViewBounds not supported.");
        }
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onDraw(Canvas canvas) {
        if (getDrawable() != null) {
            canvas.drawCircle(getWidth() / 2, getHeight() / 2, this.n, this.f);
            if (this.i != 0) {
                canvas.drawCircle(getWidth() / 2, getHeight() / 2, this.o, this.g);
            }
        }
    }

    @Override // android.view.View
    protected void onSizeChanged(int i, int i2, int i3, int i4) {
        super.onSizeChanged(i, i2, i3, i4);
        b();
    }

    public void setBorderColor(int i) {
        if (i != this.h) {
            this.h = i;
            this.g.setColor(this.h);
            invalidate();
        }
    }

    public void setBorderColorResource(@ColorRes int i) {
        setBorderColor(getContext().getResources().getColor(i));
    }

    public void setBorderWidth(int i) {
        if (i != this.i) {
            this.i = i;
            b();
        }
    }

    public void setBorderOverlay(boolean z) {
        if (z != this.s) {
            this.s = z;
            b();
        }
    }

    @Override // android.widget.ImageView
    public void setImageBitmap(Bitmap bitmap) {
        super.setImageBitmap(bitmap);
        this.j = bitmap;
        b();
    }

    @Override // android.widget.ImageView
    public void setImageDrawable(Drawable drawable) {
        super.setImageDrawable(drawable);
        this.j = a(drawable);
        b();
    }

    @Override // android.widget.ImageView
    public void setImageResource(@DrawableRes int i) {
        super.setImageResource(i);
        this.j = a(getDrawable());
        b();
    }

    @Override // android.widget.ImageView
    public void setImageURI(Uri uri) {
        super.setImageURI(uri);
        this.j = a(getDrawable());
        b();
    }

    @Override // android.widget.ImageView
    public void setColorFilter(ColorFilter colorFilter) {
        if (colorFilter != this.p) {
            this.p = colorFilter;
            this.f.setColorFilter(this.p);
            invalidate();
        }
    }

    private static Bitmap a(Drawable drawable) {
        Bitmap bitmapCreateBitmap;
        Bitmap bitmap = null;
        if (drawable == null) {
            return null;
        }
        if (drawable instanceof BitmapDrawable) {
            return ((BitmapDrawable) drawable).getBitmap();
        }
        try {
            if (drawable instanceof ColorDrawable) {
                bitmapCreateBitmap = Bitmap.createBitmap(2, 2, b);
            } else {
                bitmapCreateBitmap = Bitmap.createBitmap(drawable.getIntrinsicWidth(), drawable.getIntrinsicHeight(), b);
            }
            Canvas canvas = new Canvas(bitmapCreateBitmap);
            drawable.setBounds(0, 0, canvas.getWidth(), canvas.getHeight());
            drawable.draw(canvas);
            bitmap = bitmapCreateBitmap;
            return bitmap;
        } catch (OutOfMemoryError e) {
            return bitmap;
        }
    }

    private void b() {
        float fWidth;
        float fWidth2;
        float fHeight = 0.0f;
        if (!this.q) {
            this.r = true;
            return;
        }
        if (this.j != null) {
            this.k = new BitmapShader(this.j, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP);
            this.f.setAntiAlias(true);
            this.f.setShader(this.k);
            this.g.setStyle(Paint.Style.STROKE);
            this.g.setAntiAlias(true);
            this.g.setColor(this.h);
            this.g.setStrokeWidth(this.i);
            this.m = this.j.getHeight();
            this.l = this.j.getWidth();
            this.d.set(0.0f, 0.0f, getWidth(), getHeight());
            this.o = Math.min((this.d.height() - this.i) / 2.0f, (this.d.width() - this.i) / 2.0f);
            this.c.set(this.d);
            if (!this.s) {
                this.c.inset(this.i, this.i);
            }
            this.n = Math.min(this.c.height() / 2.0f, this.c.width() / 2.0f);
            this.e.set(null);
            if (this.l * this.c.height() > this.c.width() * this.m) {
                fWidth = this.c.height() / this.m;
                fWidth2 = (this.c.width() - (this.l * fWidth)) * 0.5f;
            } else {
                fWidth = this.c.width() / this.l;
                fWidth2 = 0.0f;
                fHeight = (this.c.height() - (this.m * fWidth)) * 0.5f;
            }
            this.e.setScale(fWidth, fWidth);
            this.e.postTranslate(((int) (fWidth2 + 0.5f)) + this.c.left, ((int) (fHeight + 0.5f)) + this.c.top);
            this.k.setLocalMatrix(this.e);
            invalidate();
        }
    }
}