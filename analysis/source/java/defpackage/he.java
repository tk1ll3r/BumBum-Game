package defpackage;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.WebView;
import android.widget.ImageButton;
import android.widget.TextView;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
public final class he extends dq implements View.OnClickListener {
    private ImageButton i;
    private ImageButton j;
    private WebView k;
    private final String l = getClass().getSimpleName();

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_vtcid, viewGroup, false);
        this.k = (WebView) this.a.findViewById(R.id.wv);
        this.i = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.j = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.i.setVisibility(4);
        this.j.setOnClickListener(this);
        this.k.getSettings().setJavaScriptEnabled(true);
        this.k.addJavascriptInterface(new hg(this, getActivity()), "HTMLOUT");
        this.k.setWebViewClient(new hf(this));
        this.k.loadUrl(this.e.b());
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ((TextView) this.g.findViewById(R.id.progress_dialog_msg)).setText(this.b.getString(R.string.logging_in));
    }

    @Override // defpackage.dq
    protected final void b() {
        ms.a("LOGIN_CHANNEL");
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        if (view.getId() == R.id.btn_close) {
            getActivity().finish();
        }
    }
}