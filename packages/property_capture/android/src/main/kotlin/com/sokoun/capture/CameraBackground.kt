package com.sokoun.capture

import android.opengl.GLES20 as GL
import android.opengl.GLES11Ext
import com.google.ar.core.Coordinates2d
import com.google.ar.core.Frame
import java.nio.ByteBuffer
import java.nio.ByteOrder

internal class CameraBackground {
    private val vertices = ByteBuffer.allocateDirect(32).order(ByteOrder.nativeOrder()).asFloatBuffer().apply { put(floatArrayOf(-1f,-1f,1f,-1f,-1f,1f,1f,1f)); position(0) }
    private val uv = ByteBuffer.allocateDirect(32).order(ByteOrder.nativeOrder()).asFloatBuffer()
    var texture = 0; private var program = 0
    fun create() {
        val ids = IntArray(1); GL.glGenTextures(1, ids, 0); texture = ids[0]
        GL.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, texture)
        GL.glTexParameteri(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, GL.GL_TEXTURE_MIN_FILTER, GL.GL_LINEAR)
        GL.glTexParameteri(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, GL.GL_TEXTURE_MAG_FILTER, GL.GL_LINEAR)
        fun shader(type: Int, source: String): Int { val id=GL.glCreateShader(type); GL.glShaderSource(id, source); GL.glCompileShader(id); return id }
        program = GL.glCreateProgram()
        GL.glAttachShader(program, shader(GL.GL_VERTEX_SHADER, "attribute vec2 a; attribute vec2 u; varying vec2 v; void main(){gl_Position=vec4(a,0.,1.);v=u;}"))
        GL.glAttachShader(program, shader(GL.GL_FRAGMENT_SHADER, "#extension GL_OES_EGL_image_external : require\nprecision mediump float; uniform samplerExternalOES t; varying vec2 v; void main(){gl_FragColor=texture2D(t,v);}"))
        GL.glLinkProgram(program)
    }
    fun draw(frame: Frame) {
        vertices.position(0); uv.position(0)
        frame.transformCoordinates2d(Coordinates2d.OPENGL_NORMALIZED_DEVICE_COORDINATES, vertices, Coordinates2d.TEXTURE_NORMALIZED, uv)
        GL.glDisable(GL.GL_DEPTH_TEST); GL.glUseProgram(program)
        GL.glActiveTexture(GL.GL_TEXTURE0); GL.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, texture)
        val a=GL.glGetAttribLocation(program,"a"); val u=GL.glGetAttribLocation(program,"u")
        vertices.position(0); uv.position(0)
        GL.glVertexAttribPointer(a,2,GL.GL_FLOAT,false,0,vertices); GL.glVertexAttribPointer(u,2,GL.GL_FLOAT,false,0,uv)
        GL.glEnableVertexAttribArray(a); GL.glEnableVertexAttribArray(u); GL.glDrawArrays(GL.GL_TRIANGLE_STRIP,0,4)
        GL.glDisableVertexAttribArray(a); GL.glDisableVertexAttribArray(u)
    }
}
