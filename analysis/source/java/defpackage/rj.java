package defpackage;

import android.text.TextPaint;
import android.text.style.ClickableSpan;
import android.view.View;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.TExpandableTextView;

/* JADX INFO: loaded from: classes.dex */
public class rj extends ClickableSpan {
    @Override // android.text.style.ClickableSpan
    public void onClick(View view) {
    }

    @Override // android.text.style.ClickableSpan, android.text.style.CharacterStyle
    public void updateDrawState(TextPaint textPaint) {
        textPaint.setUnderlineText(false);
        textPaint.setColor(TExpandableTextView.a().getResources().getColor(R.color.blue2_light));
        textPaint.setTypeface(po.a(TExpandableTextView.a(), R.raw.roboto_italic));
    }
}