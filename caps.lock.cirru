
{} (:schema-version |1)
  :modules $ {}
    |Respo/respo-router.calcit $ {} (:commit |0f6bf6aaee129685040efd25282e1a7dc21252c3)
      :ref-kind :tag
      :reference |0.12.39
      :repository |Respo/respo-router.calcit
      :dependencies $ {} $ |Respo/respo.calcit |0.20.22
    |Respo/respo-ui.calcit $ {} (:commit |132f2c907f6d71adc33fad196069b90518764747)
      :ref-kind :tag
      :reference |0.16.25
      :repository |Respo/respo-ui.calcit
      :dependencies $ {} (|Respo/respo-router.calcit |0.12.39)
        |Respo/respo.calcit |0.20.22
        |calcit-lang/js-ffi |0.2.52
    |Respo/respo.calcit $ {} (:commit |47afe2277f128a327dba7e72a29854a56e67312e)
      :ref-kind :tag
      :reference |0.20.22
      :repository |Respo/respo.calcit
      :dependencies $ {} $ |calcit-lang/js-ffi |0.2.52
    |calcit-lang/js-ffi $ {} (:commit |4a812d546ea11cb1304f800af5ad4f5fbbb3dbb1)
      :ref-kind :tag
      :reference |0.2.52
      :repository |calcit-lang/js-ffi
      :dependencies $ {}
