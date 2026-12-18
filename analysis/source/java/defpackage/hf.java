package defpackage;

import android.app.Activity;
import android.graphics.Bitmap;
import android.util.Log;
import android.webkit.WebView;
import android.webkit.WebViewClient;

/* JADX INFO: loaded from: classes.dex */
final class hf extends WebViewClient {
    private /* synthetic */ he a;

    hf(he heVar) {
        this.a = heVar;
    }

    @Override // android.webkit.WebViewClient
    public final void onPageStarted(WebView webView, String str, Bitmap bitmap) {
        this.a.a("", false);
    }

    @Override // android.webkit.WebViewClient
    public final void onPageFinished(WebView webView, String str) {
        Log.e("onPageFinished", str);
        try {
            if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
                this.a.f.dismiss();
            }
        } catch (Exception e) {
            Log.w(this.a.l, "wtf exception onPageFinished! " + e.toString());
        }
        if (str.startsWith(String.format("%1$s/accountapi/server/channel_login.aspx", this.a.e.a))) {
            webView.setVisibility(4);
            webView.loadUrl("javascript:HTMLOUT.processHTML(document.body.textContent);");
        }
    }
}