package defpackage;

import android.text.Html;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;

/* JADX INFO: loaded from: classes.dex */
public final class qh extends qc {
    private my a;

    public qh(my myVar) {
        this.a = myVar;
    }

    @Override // defpackage.qc
    public final View a(LayoutInflater layoutInflater, View view) {
        qi qiVar;
        if (this.a != null) {
            if (view == null) {
                qi qiVar2 = new qi((byte) 0);
                view = layoutInflater.inflate(R.layout.list_chat_scoin_item, (ViewGroup) null);
                qiVar2.a = (ScoinTextView) view.findViewById(R.id.chat_message);
                qiVar2.b = (ScoinTextView) view.findViewById(R.id.chat_timestamp);
                view.setTag(qiVar2);
                qiVar = qiVar2;
            } else {
                qiVar = (qi) view.getTag();
            }
            qiVar.a.setText(Html.fromHtml(this.a.c));
            qiVar.b.setText(this.a.d);
        }
        return view;
    }

    @Override // defpackage.qc
    public final Object a() {
        return this.a;
    }
}