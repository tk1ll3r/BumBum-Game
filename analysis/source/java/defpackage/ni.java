package defpackage;

import android.os.Parcel;
import android.os.Parcelable;
import com.vtcmobile.gamesdk.models.NotificationModel;

/* JADX INFO: loaded from: classes.dex */
public final class ni implements Parcelable.Creator {
    @Override // android.os.Parcelable.Creator
    public final /* synthetic */ Object createFromParcel(Parcel parcel) {
        return new NotificationModel(parcel);
    }

    @Override // android.os.Parcelable.Creator
    public final /* bridge */ /* synthetic */ Object[] newArray(int i) {
        return new NotificationModel[i];
    }
}