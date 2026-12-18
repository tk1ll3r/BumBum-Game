package defpackage;

import android.content.Context;
import android.view.View;
import android.widget.TextView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.TabPageIndicator;

/* JADX INFO: loaded from: classes.dex */
public final class rm extends TextView {
    int a;
    private /* synthetic */ TabPageIndicator b;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public rm(TabPageIndicator tabPageIndicator, Context context) {
        super(context, null, R.attr.vpiTabPageIndicatorStyle);
        this.b = tabPageIndicator;
    }

    @Override // android.widget.TextView, android.view.View
    public final void onMeasure(int i, int i2) {
        super.onMeasure(i, i2);
        if (this.b.mMaxTabWidth > 0 && getMeasuredWidth() > this.b.mMaxTabWidth) {
            super.onMeasure(View.MeasureSpec.makeMeasureSpec(this.b.mMaxTabWidth, 1073741824), i2);
        }
    }
}