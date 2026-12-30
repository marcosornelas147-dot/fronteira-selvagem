using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using UnityEditor;
using UnityEditor.Rendering;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.SceneManagement;

public static class CriarVale
{
    const string Pasta="Assets/ValeGerado";
    const string Cena=Pasta+"/Vale.unity";
    const string Biblioteca=Pasta+"/Malhas.asset";
    static string Texto(BinaryReader r) => Encoding.UTF8.GetString(r.ReadBytes(r.ReadInt32()));
    static Vector3 Vetor(BinaryReader r) => new Vector3(r.ReadSingle(), r.ReadSingle(), r.ReadSingle());
    static Mesh Modelo(BinaryReader r, int id)
    {
        int n=r.ReadInt32();
        var v=new Vector3[n]; var ns=new Vector3[n]; var uv=new Vector2[n];
        for(int j=0;j<n;j++) {
            v[j]=Vetor(r); ns[j]=Vetor(r);
            uv[j]=new Vector2(r.ReadSingle(),r.ReadSingle());
        }
        var idx=new int[r.ReadInt32()];
        for(int j=0;j<idx.Length;j++) idx[j]=r.ReadInt32();
        var m=new Mesh{name="Peça "+id,indexFormat=n>65535 ? IndexFormat.UInt32 : IndexFormat.UInt16};
        m.vertices=v; m.normals=ns; m.uv=uv; m.triangles=idx;
        m.RecalculateBounds(); m.RecalculateTangents();
        if(id==0) AssetDatabase.CreateAsset(m,Biblioteca);
        else AssetDatabase.AddObjectToAsset(m,Biblioteca);
        return m;
    }

    static Material MaterialDoVale(string tex,string cor)
    {
        var mat=new Material(Shader.Find("Universal Render Pipeline/Lit")) {name=tex+"_"+cor,enableInstancing=true};
        ColorUtility.TryParseHtmlString("#"+cor,out Color tinta);
        mat.SetColor("_BaseColor",tinta);
        mat.SetFloat("_Smoothness",tex=="couro" ? .36f : .16f);
        if(!String.IsNullOrEmpty(tex)) {
            mat.SetTexture("_BaseMap",Resources.Load<Texture2D>(tex));
            var normal=Resources.Load<Texture2D>(tex+"_n");
            if(normal) {mat.SetTexture("_BumpMap",normal); mat.EnableKeyword("_NORMALMAP");}
        }
        if(tex=="folha" || tex=="capim" || tex=="salvia") {
            mat.SetFloat("_Cull",0); mat.SetFloat("_AlphaClip",1); mat.SetFloat("_Cutoff",.44f);
            mat.EnableKeyword("_ALPHATEST_ON"); mat.SetOverrideTag("RenderType","TransparentCutout");
            mat.renderQueue=(int)RenderQueue.AlphaTest;
        }
        AssetDatabase.AddObjectToAsset(mat,Biblioteca);
        return mat;
    }

    static void PrepararURP()
    {
        const string pkg="Packages/com.unity.render-pipelines.universal";
        var renderer=ScriptableObject.CreateInstance<UniversalRendererData>();
        AssetDatabase.CreateAsset(renderer,Pasta+"/Renderizador.asset");
        ResourceReloader.ReloadAllNullIn(renderer,pkg);
        EditorUtility.SetDirty(renderer);
        var asset=UniversalRenderPipelineAsset.Create(renderer);
        asset.renderScale=.85f;
        asset.shadowDistance=42;
        asset.msaaSampleCount=2;
        AssetDatabase.CreateAsset(asset,Pasta+"/FronteiraURP.asset");
        GraphicsSettings.defaultRenderPipeline=asset;
        QualitySettings.renderPipeline=asset;
        foreach(var path in Directory.GetFiles("Assets/Resources","*_n.png")) {
            if(AssetImporter.GetAtPath(path.Replace('\\','/')) is TextureImporter imp) {
                imp.textureType=TextureImporterType.NormalMap;
                imp.SaveAndReimport();
            }
        }
    }

    [MenuItem("Fronteira/Criar ou abrir o vale")]
    public static void Montar()
    {
        if(!Application.isBatchMode && !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
        if(File.Exists(Cena)) {EditorSceneManager.OpenScene(Cena);return;}
        if(!AssetDatabase.IsValidFolder(Pasta)) AssetDatabase.CreateFolder("Assets","ValeGerado");
        PrepararURP();
        var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        var modelos=new List<Mesh>();
        var materiais=new Dictionary<string,Material>();
        using(var r=new BinaryReader(File.OpenRead("Assets/Resources/vale.bytes"))) {
            var objetos=new Transform[r.ReadInt32()];
            for(int i=0;i<objetos.Length;i++) {
                int pai=r.ReadInt32();
                var go=new GameObject(Texto(r));
                var tf=objetos[i]=go.transform;
                if(pai>=0) tf.SetParent(objetos[pai],false);
                go.SetActive(r.ReadByte()!=0);
                tf.localPosition=Vetor(r);
                tf.localRotation=new Quaternion(r.ReadSingle(),r.ReadSingle(),r.ReadSingle(),r.ReadSingle());
                tf.localScale=Vetor(r);
                string placa=Texto(r);
                if(placa!="") {
                    var text=go.AddComponent<TextMesh>();
                    text.font=Resources.Load<Font>("Rye");
                    text.GetComponent<MeshRenderer>().sharedMaterial=text.font.material;
                    text.fontSize=64; text.text=placa; text.anchor=TextAnchor.MiddleCenter;
                    text.characterSize=Mathf.Min(.135f,1.38f/placa.Length);
                    text.color=new Color(1,.92f,.72f);
                }
                int k=r.ReadInt32();
                if(k<0) continue;
                if(k==modelos.Count) modelos.Add(Modelo(r,k));
                var tex=Texto(r); var col=Texto(r);
                if(!materiais.ContainsKey(tex+col)) materiais[tex+col]=MaterialDoVale(tex,col);
                go.AddComponent<MeshFilter>().sharedMesh=modelos[k];
                go.AddComponent<MeshRenderer>().sharedMaterial=materiais[tex+col];
            }
            if(r.BaseStream.Position!=r.BaseStream.Length) throw new InvalidDataException("Dados excedentes");
        }
        var cam=new GameObject("Câmera",typeof(Camera),typeof(AudioListener));
        cam.tag="MainCamera";
        var sol=new GameObject("Sol").AddComponent<Light>();
        sol.type=LightType.Directional; sol.shadows=LightShadows.Soft;
        sol.color=new Color(1,.83f,.65f);
        RenderSettings.sun=sol; RenderSettings.ambientMode=AmbientMode.Flat;
        RenderSettings.ambientLight=new Color(.52f,.54f,.61f);
        RenderSettings.fog=true; RenderSettings.fogColor=new Color(.94f,.77f,.6f); RenderSettings.fogDensity=.004f;
        new GameObject("Controle do vale").AddComponent<ValeController>();
        PlayerSettings.productName="Fronteira Selvagem";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android,"br.fronteira.valeurp");
        PlayerSettings.defaultInterfaceOrientation=UIOrientation.LandscapeLeft;
        PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android,ScriptingImplementation.IL2CPP);
        PlayerSettings.Android.targetArchitectures=AndroidArchitecture.ARM64 | AndroidArchitecture.ARMv7;
        PlayerSettings.Android.minSdkVersion=AndroidSdkVersions.AndroidApiLevel24;
        AssetDatabase.SaveAssets();
        EditorSceneManager.SaveScene(scene,Cena);
        EditorBuildSettings.scenes=new[]{new EditorBuildSettingsScene(Cena,true)};
    }

    [MenuItem("Fronteira/Gerar APK URP")]
    public static void Android()
    {
        Montar();
        if(SceneManager.GetActiveScene().path!=Cena) throw new Exception("Abra a cena do vale.");
        Directory.CreateDirectory("Build");
        var relatorio=BuildPipeline.BuildPlayer(new[]{Cena},"Build/FronteiraURP.apk",BuildTarget.Android,BuildOptions.None);
        if(relatorio.summary.result!=BuildResult.Succeeded) throw new Exception("Falha na compilação. Veja o Console.");
    }
}
