// Generated: what @telenokapp answers `t1 cfg` and `t1 ev` with, cut as telenok/server/src/inline.rs
// does (raw DEFLATE by zlib, base64url, `t1 <k>/<n> <slice>`, 8 chunks a page). The config is the signed
// envelope built into mthell (version 1795631114, 44 routes, key k1).
enum TelenokInlineFixtures {
    static let configVersion: UInt64 = 1795631114
    static let configRoutes = 44
    static let configBytes = 8360
    static let configAnswer: [(texts: [String], nextOffset: String?)] = [
        (texts: [
            "t1 1/1 zVnbcttWEvwXPnux5zY3_8oqlTrXmGVZUpFUEm_K_74NyJuy5IQgFJsJVbwBENF9ZqanB_htN-4PH_Jp99a_2b3vH3dvd-_97s3uIX-8vc8NX3-7-XzIzXzMze7nfjju7-_mb2LE0XufsHl_PD729uPTYV_uOJ1uscnh0-H-8dSP-PIf_Oa-4cPN7oGj1UShpKF2s8NR7_d3T7s-nB4O979-XDbuH5ZNXnTyLk0huYnSsufh_rCckmg-xbHXQz8txwZ1ZFLxuxI1kTZxPaVaipbEXcvy36f80wII4B5_rLc93y2bj_sPD7f9ZvfDpzdfQBUnsQSR0phXoaYZaZx8CpOX-CXUlOJzpK1ZaEFyLUkox6a5Ui2ktdXcY3AWzmFt7SVOLjmzN-1k9G1xsueKOAWSVJxoziUOiZ0jFlXaSNtwVo7a8FOuJrce-gigIU3eA6zoWaC954i0ylSrcANES5x9JM4ch7MkjVvoHJjwHDxClyB0Dnz_Khk4DwmjsFZO2xY5rGCvxWVlGlVzU5bglURqVCq5ZK1FohCDAZsksEgS2Jglicd248oVWyPeDa9lG6vhOlWcMASfvy0riaFmHtTFaRIrvUY_vxL1piNE8CGkV-Ih8q1ZBWRqM-vFgq6yCs5PaRKZaIVRczZKdN1KtkQ9dmhDUKHkY9WKlJsjFMBJmJBhjj2ehExLM1N8Hkv8IjKwbeOD_M-em_Oh0vX4LHnXvy2TUrhUFTc8tcuZ8GoFkcaB96DYW4B1YMFGbINcgDiILqgNmIcgKRdWmxXAJ-eTqkbp9Ers-gfgTVt0SsMjwsGLjJFbKjZaGZEsh2Xp5_IYwksx6GvAI9bRch2ktK696qYkU_RT8Csrz9bVrKn1ytpDcDWDAhGqPyCdIJnImMSMOkZdALghEhkx8IsWo70gy2zRAZqPAVG3UFWxJcPiRpVuoVltKiOVv53m9yLprFYqPttI662Iw1MLnV2Ut7-9jcY4PFSnUv7cQc56gITYBJtIwGEFOsF-8kCJag4FlV-ttByUK4U8uo0lQE_KDNeF5Z8pwAEhhH3uMiiujVRasYrTBIVYrvdOmmBZl_7Ja2aGqlouwQXkUxeyYZydJCocm9T2jAoUIc0ZhizyszYsW2lrw5TRKLWeva_lH0XlNT0mJ22jN1hrWbft9pRhPsYJnmRNq0NWlIhoQjOpSLgxmstWdLQBX9idLA_ARruBbtfXUqg1mRuh4jf6BVUC7IknAg1L_xQKHt6tDw0xDLooChFef5bj87bFrTxegMQEety3fmbIG6O0mmo1I7_eMWjJFCzz876OBHffGWcjqKaXWePaFpw-XBtoUWsYxFtwZQtQuTJOgunlpKX0C-zclwvqz5eYWI8pqVdJaEGY8smbj242DYHguTcDZYLvtFhqk7QJKF8ZKAVL3aWQUojrQOVJeJ17PqioiPvOONs8H7pSnHm9pNsR5l4GVD4_81LH0FHR10YollPFwNb90BKzVLjSvhln9Rhqcm89GG_AmfS6MHOE5RouR3eZefh9Oc-PdRH-VqoW30NLg-FKXYEF7zJ8DsC_Gac3EgNF7qoXNNW0XH6aG6uPzwKPEfB7Z-jwFU0pRtd8vAAqP12Xcah9sStDLXBuHYVEGI3Wp2KPacTpZDp9vgR4xb6ExUDiN61lm4zqlWU0-ijJhVS1udfr_RVWdIxkOfeSkazrWQqkCpDEL0LPGKRfmtQOYRohFt-EtbqUFXIVzc-DN2aHeQY1ibMtxTCX5gs7mK8x9cg8QPT5esmfmNYvSf3BYK0ttspBSrmAEPLYq59tt8j5FMHwnTgosv-rFNH2mhRJOdkghDhZ2CK5QteV3FpLjB6dVkfZZlqvbbJyx9jYTXNrtkXGQrxy0SGLRorNsbpx6ZIGmKzkzzeG1v7Cmn59rycGrerMtCbeBJPXYHp20XkstMMrnqPie1TuUMyYW9sC85eSqrlSSdS_GAJ-6eUZRPt8N8rNUFdum1XtscNtBCKBeA1pGC5nGasu1FGeIvHu_vh0fH7YT8fHw8AZp7L_779lAJDFlnN6eUXq_6DenU4Px5dcUizdIoQBknmWi1fIgU-TyeRWmHjJaOzDDc2utlI0K7PjgvxzcKX2nMnM4OeH49j_Ot3e327BHn2jPgqRH-E8dgkTC4QXA6OtgMd8gZ7goGiqLbvcaw5UfZGmjsLnq66_g393f5cPd_lDfzeV2_uf_gQ93o_39X0__es23_WveHgPe-2cZRr-shjwagxcxMiPzOZca4u9V-P5hmDIQXWMNp7T-LDHXz8dpvJ4eHx3ynfT4XEtEj982r2B3Px0l0-Ph757uyt4-PlmpGNkrliM88khBgol78RYx0K9VdR36z3CA0RIhHEg37KGbJ2G8Qg5j-7jfIujhSGE3uzDQKllUgwf-HfGKWTU5Bs7ij3IoCjO7z79Dw",
        ], nextOffset: nil),
    ]
    static let eventsAckAnswer: [(texts: [String], nextOffset: String?)] = [
        (texts: [
            "t1 1/1 q1YqSCwqUbIy1AEzipWsjHSUMhLLUoFCtQA",
        ], nextOffset: nil),
    ]
    static let eventsResultAnswer: [(texts: [String], nextOffset: String?)] = [
        (texts: [
            "t1 1/1 q1ZKTE5OLShJTVGyMtZRKkrNSk0GcwxqAQ",
        ], nextOffset: nil),
    ]
}
