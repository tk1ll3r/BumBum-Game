package defpackage;

import android.app.Activity;
import android.app.ProgressDialog;
import android.content.Context;
import android.os.Bundle;
import android.support.annotation.Nullable;
import android.support.v4.app.Fragment;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
public abstract class dq extends Fragment {
    protected View a;
    protected Context b;
    protected mw c;
    protected mt d;
    protected mu e;
    protected ProgressDialog f;
    protected View g;
    protected final String h = getClass().getSimpleName();

    protected abstract void a();

    protected abstract void b();

    @Override // android.support.v4.app.Fragment
    public void onActivityCreated(Bundle bundle) {
        super.onActivityCreated(bundle);
        setRetainInstance(true);
        b();
    }

    @Override // android.support.v4.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        this.b = getActivity();
        ms.a(this.b.getApplicationContext());
        this.d = new mt(this.b);
        this.c = mw.a().a(this.b);
        this.e = mu.a().a(this.b, this.c.g(), this.c.h());
        this.f = new ProgressDialog(this.b);
        this.g = ((LayoutInflater) getActivity().getSystemService("layout_inflater")).inflate(R.layout.progress_dialog_with_bg, (ViewGroup) null);
        ((TextView) this.g.findViewById(R.id.progress_dialog_msg)).setText(this.b.getString(R.string.loading));
        a();
    }

    @Override // android.support.v4.app.Fragment
    public void onAttach(Activity activity) {
        this.b = getActivity();
        super.onAttach(activity);
    }

    @Override // android.support.v4.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, @Nullable ViewGroup viewGroup, @Nullable Bundle bundle) {
        return super.onCreateView(layoutInflater, viewGroup, bundle);
    }

    @Override // android.support.v4.app.Fragment
    public void onDetach() {
        mu.a((Object) this.h);
        super.onDetach();
    }

    public final void a(String str, boolean z) {
        if (this.f == null) {
            this.f = new ProgressDialog(this.b);
            this.g = ((LayoutInflater) getActivity().getSystemService("layout_inflater")).inflate(R.layout.progress_dialog_with_bg, (ViewGroup) null);
        }
        if (!z) {
            this.f.setCancelable(false);
        }
        if (!((Activity) this.b).isFinishing()) {
            this.f.show();
            TextView textView = (TextView) this.g.findViewById(R.id.progress_dialog_msg);
            if (TextUtils.isEmpty(str)) {
                textView.setText(this.b.getString(R.string.loading));
            } else {
                textView.setText(str);
            }
            this.f.setContentView(this.g);
        }
    }

    @Override // android.support.v4.app.Fragment
    public void onDestroy() {
        if (this.f != null && this.f.isShowing()) {
            this.f.dismiss();
        }
        super.onDestroy();
    }
}