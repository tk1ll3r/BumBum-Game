package defpackage;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.TextView;
import com.android.volley.toolbox.NetworkImageView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.NotificationModel;
import com.vtcmobile.gamesdk.widgets.RelativeTimeTextView;

/* JADX INFO: loaded from: classes.dex */
public final class qd extends qc {
    private NotificationModel a;

    public qd(NotificationModel notificationModel) {
        this.a = notificationModel;
    }

    @Override // defpackage.qc
    public final View a(LayoutInflater layoutInflater, View view) {
        qe qeVar;
        byte b = 0;
        if (view == null) {
            view = layoutInflater.inflate(R.layout.list_notification_item, (ViewGroup) null);
            qe qeVar2 = new qe(b);
            qeVar2.a = (TextView) view.findViewById(R.id.tv_notification_title);
            qeVar2.b = (TextView) view.findViewById(R.id.tv_notification_summary);
            qeVar2.c = (RelativeTimeTextView) view.findViewById(R.id.tv_notification_time);
            qeVar2.d = (NetworkImageView) view.findViewById(R.id.notification_thumb);
            qeVar2.e = (ImageView) view.findViewById(R.id.img_notification_status);
            view.setTag(qeVar2);
            qeVar = qeVar2;
        } else {
            qeVar = (qe) view.getTag();
        }
        if (this.a != null) {
            qeVar.a.setText(this.a.c);
            qeVar.b.setText(this.a.b);
            qeVar.c.setReferenceTime(this.a.e * 1000);
            if (this.a.f) {
                qeVar.e.setVisibility(4);
            } else {
                qeVar.e.setVisibility(0);
            }
            qeVar.d.setImageUrl(this.a.d, mx.b());
        }
        return view;
    }

    @Override // defpackage.qc
    public final Object a() {
        return this.a;
    }
}