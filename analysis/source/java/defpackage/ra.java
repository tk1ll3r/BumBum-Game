package defpackage;

import android.os.Parcel;
import android.os.Parcelable;
import android.view.View;

/* JADX INFO: loaded from: classes.dex */
public final class ra extends View.BaseSavedState {
    public static final Parcelable.Creator CREATOR = new rb();
    private long a;

    public ra(Parcelable parcelable) {
        super(parcelable);
    }

    @Override // android.view.View.BaseSavedState, android.view.AbsSavedState, android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        super.writeToParcel(parcel, i);
        parcel.writeLong(this.a);
    }

    /* synthetic */ ra(Parcel parcel, byte b) {
        this(parcel);
    }

    private ra(Parcel parcel) {
        super(parcel);
        this.a = parcel.readLong();
    }
}