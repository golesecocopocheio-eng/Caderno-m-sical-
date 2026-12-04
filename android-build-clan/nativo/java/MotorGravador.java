package br.bar.clanmusicstudio;

/** Ponte com o motor em C++ (Oboe). */
public class MotorGravador {
    static { System.loadLibrary("motoraudio"); }
    public static native boolean abrir(String caminho);
    public static native void pausar(boolean p);
    public static native float[] nivel();
    public static native String info();
    public static native long[] parar();
}
