package defpackage;

import android.graphics.Bitmap;
import android.text.Html;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import com.android.volley.toolbox.NetworkImageView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;

/* JADX INFO: loaded from: classes.dex */
public final class qj extends qc {
    private my a;
    private String b;

    public qj(my myVar, String str) {
        this.a = myVar;
        this.b = str;
    }

    @Override // defpackage.qc
    public final View a(LayoutInflater layoutInflater, View view) {
        qk qkVar;
        byte b = 0;
        if (this.a != null) {
            if (view == null) {
                qk qkVar2 = new qk(this, b);
                view = layoutInflater.inflate(R.layout.list_chat_user_item, (ViewGroup) null);
                qkVar2.b = (NetworkImageView) view.findViewById(R.id.avatar);
                qkVar2.a = (ScoinTextView) view.findViewById(R.id.chat_message);
                qkVar2.c = (ScoinTextView) view.findViewById(R.id.chat_timestamp);
                qkVar2.d = (NetworkImageView) view.findViewById(R.id.img_attachfile);
                view.setTag(qkVar2);
                qkVar = qkVar2;
            } else {
                qkVar = (qk) view.getTag();
                qkVar.d.setImageUrl(null, mx.b());
            }
            qkVar.a.setText(Html.fromHtml(this.a.c));
            qkVar.c.setText(this.a.d);
            qkVar.b.setImageUrl(pp.e(this.b), mx.b());
            if (qkVar.d != null && !TextUtils.isEmpty(this.a.a)) {
                qkVar.d.setImageUrl(this.a.a, mx.b());
                qkVar.d.setVisibility(0);
            } else {
                if (qkVar.d != null) {
                    Bitmap bitmap = this.a.f;
                }
                qkVar.d.setVisibility(8);
            }
        }
        return view;
    }

    @Override // defpackage.qc
    public final Object a() {
        return this.a;
    }
}