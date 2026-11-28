# Room builds databases by reflection (<Name>_Impl); R8 full mode strips them and WorkManager crashes at startup.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class androidx.work.impl.** { *; }
