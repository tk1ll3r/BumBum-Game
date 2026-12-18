package defpackage;

import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import com.android.volley.toolbox.NetworkImageView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.NotificationModel;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;

/* JADX INFO: loaded from: classes.dex */
public final class qf extends qc {
    private NotificationModel a;

    public qf(NotificationModel notificationModel) {
        this.a = notificationModel;
    }

    @Override // defpackage.qc
    public final View a(LayoutInflater layoutInflater, View view) {
        View viewInflate = layoutInflater.inflate(R.layout.list_quest_item, (ViewGroup) null);
        qg qgVar = new qg((byte) 0);
        qgVar.a = (ScoinTextView) viewInflate.findViewById(R.id.tv_quest_title);
        qgVar.b = (NetworkImageView) viewInflate.findViewById(R.id.quest_thumb);
        viewInflate.findViewById(R.id.tv_quest_status);
        qgVar.c = (ScoinButton) viewInflate.findViewById(R.id.btn_quest_action);
        viewInflate.setTag(qgVar);
        if (this.a != null) {
            qgVar.a.setText(this.a.b);
            if (this.a.h > 0) {
                qgVar.c.setText("+" + this.a.h);
                if (TextUtils.equals(this.a.i, "INGAME")) {
                    qgVar.c.setCompoundDrawablesWithIntrinsicBounds(0, 0, R.drawable.ic_diamond, 0);
                } else if (TextUtils.equals(this.a.i, "HEART")) {
                    qgVar.c.setCompoundDrawablesWithIntrinsicBounds(0, 0, R.drawable.ic_heart, 0);
                } else if (TextUtils.equals(this.a.i, "SCOIN")) {
                    qgVar.c.setCompoundDrawablesWithIntrinsicBounds(0, 0, R.drawable.ic_circle_scoin_white, 0);
                } else if (TextUtils.equals(this.a.i, "GIFTCODE")) {
                    qgVar.c.setCompoundDrawablesWithIntrinsicBounds(0, 0, R.drawable.ic_giftcode_white, 0);
                }
                qgVar.c.setVisibility(0);
            } else {
                qgVar.c.setVisibility(4);
            }
            qgVar.b.setImageUrl(this.a.d, mx.b());
        }
        return viewInflate;
    }

    @Override // defpackage.qc
    public final Object a() {
        return this.a;
    }
}