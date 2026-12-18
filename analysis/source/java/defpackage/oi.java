package defpackage;

import android.os.Parcel;
import android.os.Parcelable;
import com.vtcmobile.gamesdk.models.ScoinTransResult;

/* JADX INFO: loaded from: classes.dex */
public final class oi implements Parcelable.Creator {
    @Override // android.os.Parcelable.Creator
    public final /* synthetic */ Object createFromParcel(Parcel parcel) {
        return new ScoinTransResult(parcel);
    }

    @Override // android.os.Parcelable.Creator
    public final /* bridge */ /* synthetic */ Object[] newArray(int i) {
        return new ScoinTransResult[i];
    }
}