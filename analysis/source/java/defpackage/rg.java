package defpackage;

import android.text.Html;
import android.text.method.LinkMovementMethod;
import android.view.ViewTreeObserver;
import android.widget.TextView;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import com.vtcmobile.gamesdk.widgets.TExpandableTextView;

/* JADX INFO: loaded from: classes.dex */
public final class rg implements ViewTreeObserver.OnGlobalLayoutListener {
    private final /* synthetic */ ScoinTextView a;
    private final /* synthetic */ int b;
    private final /* synthetic */ String c;
    private final /* synthetic */ ScoinTextView d;
    private final /* synthetic */ boolean e;

    public rg(ScoinTextView scoinTextView, int i, String str, ScoinTextView scoinTextView2, boolean z) {
        this.a = scoinTextView;
        this.b = i;
        this.c = str;
        this.d = scoinTextView2;
        this.e = z;
    }

    @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
    public final void onGlobalLayout() {
        this.a.getViewTreeObserver().removeGlobalOnLayoutListener(this);
        if (this.b == 0) {
            this.a.setText(((Object) this.a.getText().subSequence(0, (this.a.getLayout().getLineEnd(0) - this.c.length()) + 1)) + " " + this.c);
            this.a.setMovementMethod(LinkMovementMethod.getInstance());
            this.a.setText(TExpandableTextView.a(Html.fromHtml(this.a.getText().toString()), this.a, this.d, this.b, this.c, this.e), TextView.BufferType.SPANNABLE);
            return;
        }
        if (this.b > 0 && this.a.getLineCount() >= this.b) {
            this.a.setText(((Object) this.a.getText().subSequence(0, (this.a.getLayout().getLineEnd(this.b - 1) - this.c.length()) + 1)) + " " + this.c);
            this.a.setMovementMethod(LinkMovementMethod.getInstance());
            this.a.setText(TExpandableTextView.a(Html.fromHtml(this.a.getText().toString()), this.a, this.d, this.b, this.c, this.e), TextView.BufferType.SPANNABLE);
            return;
        }
        int lineEnd = this.a.getLayout().getLineEnd(this.a.getLayout().getLineCount() - 1);
        this.a.setText(((Object) this.a.getText().subSequence(0, lineEnd)) + " " + this.c);
        this.a.setMovementMethod(LinkMovementMethod.getInstance());
        this.a.setText(TExpandableTextView.a(Html.fromHtml(this.a.getText().toString()), this.a, this.d, lineEnd, this.c, this.e), TextView.BufferType.SPANNABLE);
    }
}