package defpackage;

import android.os.Build;
import android.view.MotionEvent;
import android.view.View;
import com.vtcmobile.gamesdk.widgets.FloatButton;

/* JADX INFO: loaded from: classes.dex */
public final class qu implements View.OnTouchListener {
    private int a;
    private int b;
    private float c;
    private float d;
    private /* synthetic */ FloatButton e;

    public qu(FloatButton floatButton) {
        this.e = floatButton;
    }

    @Override // android.view.View.OnTouchListener
    public final boolean onTouch(View view, MotionEvent motionEvent) {
        switch (motionEvent.getAction()) {
            case 0:
                this.a = FloatButton.h(this.e).x;
                this.b = FloatButton.h(this.e).y;
                this.c = motionEvent.getRawX();
                this.d = motionEvent.getRawY();
                if (Build.VERSION.SDK_INT >= 11) {
                    FloatButton.a(this.e).setAlpha(FloatButton.b(this.e));
                }
                if (FloatButton.c(this.e) != null) {
                    FloatButton.c(this.e).setAlpha(1.0f);
                }
                this.e.invalidate();
                if (FloatButton.f(this.e) == null) {
                    return true;
                }
                FloatButton.f(this.e).onTouch(FloatButton.g(this.e));
                return true;
            case 1:
                FloatButton.i(this.e).start();
                int width = FloatButton.a(this.e).getWidth();
                int height = FloatButton.a(this.e).getHeight();
                if (Math.abs(((((int) (motionEvent.getRawX() - this.c)) + width) * (((int) (motionEvent.getRawY() - this.d)) + height)) - (width * height)) <= 1000) {
                    this.e.a();
                    view.performClick();
                } else {
                    if (FloatButton.h(this.e).x < 0 || FloatButton.h(this.e).x > FloatButton.j(this.e) - (this.e.c / 2) || FloatButton.h(this.e).y < 0 || FloatButton.h(this.e).y > FloatButton.k(this.e) - (this.e.c / 2)) {
                        FloatButton.l(this.e);
                    }
                    if (FloatButton.f(this.e) != null) {
                        FloatButton.f(this.e).onStopDrag(FloatButton.g(this.e));
                    }
                    FloatButton floatButton = this.e;
                    return true;
                }
                break;
            case 2:
                FloatButton.h(this.e).x = this.a + ((int) (motionEvent.getRawX() - this.c));
                FloatButton.h(this.e).y = this.b + ((int) (motionEvent.getRawY() - this.d));
                try {
                    FloatButton.m(this.e).updateViewLayout(FloatButton.g(this.e), FloatButton.h(this.e));
                    break;
                } catch (Exception e) {
                }
                if (FloatButton.f(this.e) == null) {
                    return true;
                }
                FloatButton.f(this.e).onDragging(FloatButton.g(this.e));
                return true;
        }
        return false;
    }
}