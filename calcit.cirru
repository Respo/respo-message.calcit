
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |respo-message
  :entries $ {} $ :default
    {} (:init-fn 'respo-message.main/main!) (:reload-fn 'respo-message.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'respo-message.schema/Op
  :files $ {}
    'respo-message.action $ %{} 'FileEntry
      :defs $ {}
        'clear $ %{} 'CodeEntry
          :doc "|Action tag for clearing all messages. Use it with dispatch! to remove all displayed messages at once."
          :code $ quote $ def clear :message/clear
          :examples $ []
            quote $ assert= true $ tag? respo-message.action/clear
            quote $ assert= true $ respo-message.action/message-action? respo-message.action/clear
          :schema $ quote Tag
        'create $ %{} 'CodeEntry
          :doc "|Action tag for creating a new message. Use it with dispatch! to display a toast message."
          :code $ quote $ def create :message/create
          :examples $ []
            quote $ assert= true $ tag? respo-message.action/create
            quote $ assert= true $ respo-message.action/message-action? respo-message.action/create
          :schema $ quote Tag
        'dict $ %{} 'CodeEntry
          :doc "|Dictionary of all message action tags. Useful for pattern matching and validation."
          :code $ quote $ def dict
            {} (:create create) (:remove-one remove-one) (:clear clear)
          :examples $ []
            quote $ assert= true $ .some? (get respo-message.action/dict :create)
            quote $ assert= 3 $ count respo-message.action/dict
          :schema $ quote $ Map Tag Tag
        'gen-tag $ %{} 'CodeEntry
          :code $ quote $ defn gen-tag (x)
            to-tag $ str x |_GEN_ 0
          :schema $ quote $ Fn String (-> Tag)
        'message-action? $ %{} 'CodeEntry
          :doc "|Predicate function to check if an operation is a message action. Returns true for create, clear, and remove-one actions."
          :code $ quote $ defn message-action? (op)
            match (try-decode-map-as op Tag)
              (:ok tag-op)
                includes? (#{} clear create remove-one) tag-op
              (:err _) false
          :examples $ []
            quote $ assert= true $ respo-message.action/message-action? respo-message.action/create
            quote $ assert= false $ respo-message.action/message-action? :unknown-action
          :schema $ quote $ Fn T (-> Bool) (:generics T)
          :tests $ [] $ %{} 'TestEntry (:name |accepts-only-message-tags)
            :code $ quote $ do
              assert= true $ message-action? clear
              assert= true $ message-action? create
              assert= true $ message-action? remove-one
              assert= false $ message-action? :unknown-action
              assert= false $ message-action? $
                fn ()
                  fn-type $ Fn
                    -> $ JsNullish Number
                    :features :js-ffi
                  , nil
              assert= false $ message-action? false
              assert= false $ message-action? |message/create
            :tags $ #{} :unit
        'remove-one $ %{} 'CodeEntry
          :doc "|Action tag for removing a specific message. Messages can be identified by :id or :token field."
          :code $ quote $ def remove-one :message/remove-one
          :examples $ []
            quote $ assert= true $ tag? respo-message.action/remove-one
            quote $ assert= true $ respo-message.action/message-action? respo-message.action/remove-one
          :schema $ quote Tag
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.action
    'respo-message.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (store)
            let
                messages $ decode-map-as (:messages store)
                  Map String $ Map Tag schema/MessageField
                states $ bind-states-op (:states store) schema/make-states-op
              div
                {}
                  :class-name $ str-spaced css/global css/fullscreen
                  :style $ {} $ :padding 16
                div
                  {} $ :class-name css/row
                  button
                    {} (:class-name css/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        let
                            new-token $ generate-id!
                            lorem-text $
                              js-cast lorem-ipsum/loremIpsum $ Fn $ -> String
                            payload $ -> (schema/default-message) (.assoc :token new-token) (.assoc :text lorem-text)
                          d! $ schema/Op :message/create payload
                          browser/set-timeout!
                            fn ()
                              d! $ schema/Op :message/remove-one $ {} (:token new-token)
                              , &unit
                            , 2000
                          , &unit
                    <> |Try
                  space-x 16
                  button
                    {} (:class-name css/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ schema/Op :message/clear
                    <> |Clear
                comp-toast-demo $ >> states :toasts
                comp-messages messages
                  {} $ :bottom? false
                  fn (info d!)
                    fn-type $ Fn (Map Tag schema/MessageField)
                      Fn schema/Op $ -> Unit
                      -> Unit
                    d! $ schema/Op :message/remove-one info
                if config/dev?
                  comp-inspect |messages messages $ {}
                  , nil
          :schema $ quote $ Fn schema/Store (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-toast-demo $ %{} 'CodeEntry
          :doc "|Demo section showcasing bind-states-op + use-toast (.info!, .warn!, .error!, .clear!, .ui)."
          :code $ quote $ defcomp comp-toast-demo (states)
            let
                toast $ use-toast states $ -> (toast-options) (.with-bottom true) (.with-max-items 5)
              div ({})
                div
                  {} (:class-name css/row)
                    :style $ {} (:margin-top 16) (:align-items :center)
                  button
                    {} (:class-name css/button)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .info! toast "|Saved snapshot" d!
                    <> "|Toast Info"
                  space-x 12
                  button
                    {} (:class-name css/button)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .warn! toast "|Latency warning" d!
                    <> "|Toast Warn"
                  space-x 12
                  button
                    {} (:class-name css/button)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .error! toast "|Sync failed" d!
                    <> "|Toast Error"
                  space-x 12
                  button
                    {} (:class-name css/button)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .clear! toast d!
                    <> "|Clear Toasts"
                  space-x 12
                  span
                    {} $ :style $ {} (:font-size 13)
                      :color $ hsl 0 0 45
                    <> $ str "|Toasts: " $ toast-count toast
                .ui toast
          :schema $ quote $ Fn respo.schema/States (-> respo.schema/Component) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |binds-states-op-with-use-toast)
            :code $ quote $ do (clear-all-ephemeral-refs!)
              let
                  *ops $ ref $ assert-type ([]) (List schema/Op)
                  collect! $ fn (op)
                    fn-type $ Fn schema/Op (-> Unit) (:features :io :state)
                    swap! *ops $ fn (xs) (append xs op)
                    , &unit
                  states0 $ bind-states-op (:states schema/store) schema/make-states-op
                  opts $ -> (toast-options) (.with-bottom true) (.with-max-items 5)
                  toast0 $ use-toast (>> states0 :toasts) opts
                  demo0 $ comp-toast-demo $ >> states0 :toasts
                assert= :comp-toast-demo $ :name demo0
                .info! toast0 "|Bound info" collect!
                assert= 1 $ count @*ops
                let
                    op0 $ .unwrap $ first @*ops
                    next-states $ match op0
                      (:states cursor s)
                        as-states-map $ respo.cursor/update-state-tree (:states schema/store) cursor s
                      _ $ :states schema/store
                    bound-next $ bind-states-op next-states schema/make-states-op
                    toast1 $ use-toast (>> bound-next :toasts) opts
                  assert= 1 $ toast-count toast1
                  assert=
                    [] $ ToastItem :id |toast-1 :text "|Bound info" :kind :info :created-at 1
                    .items toast1
                  assert= :comp-toast-demo $ :name $ comp-toast-demo (>> bound-next :toasts)
              clear-all-ephemeral-refs!
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.comp.container $ :require
          respo.util.format :refer $ hsl
          respo-ui.css :as css
          respo.core :refer $ defcomp div span button <> >> as-states-map
          respo-ui.core :as ui
          respo.comp.space :refer $ space-x
          respo.hooks :refer $ bind-states-op RespoPlugin clear-all-ephemeral-refs!
          respo-message.comp.messages :refer $ comp-messages
          respo-message.core :refer $ ToastItem ToastOptionsOps ToastHookOps toast-options toast-count use-toast
          respo-message.schema :as schema
          |lorem-ipsum :as lorem-ipsum
          respo-message.action :as action
          respo.comp.inspect :refer $ comp-inspect
          respo-message.config :as config
          js-ffi.browser :as browser
    'respo-message.comp.message $ %{} 'FileEntry
      :defs $ {}
        'comp-message $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-message (idx message options on-remove!)
            let
                bottom? $ match (get options :bottom?)
                  (:some value)
                    match (try-decode-map-as value Bool)
                      (:ok b) b
                      (:err _) false
                  (:none) false
                message-style $ message-style-of message
                message-timestamp $ message-time message
                message-text $ message-text-of message
              [] (effect-fade message idx bottom?)
                div
                  {} (:class-name css-message)
                    :style $ &merge message-style $ if bottom?
                      {} $ :bottom $ str
                        + 8 $ * idx 40
                        , |px
                      {} (:top |8px)
                        :transform $ str "|translate(0," (* idx 40) "|px)"
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op $ -> Unit
                        -> Unit
                      on-remove!
                        ->
                          {} (:index idx) (:time message-timestamp)
                          with-present :id $ get message :id
                          with-present :token $ get message :token
                        , d!
                      , &unit
                  <> message-text
          :schema $ quote $ Fn Number (Map Tag schema/MessageField) (Map Tag OptionValue)
            Fn (Map Tag schema/MessageField)
              Fn *dispatch-op $ -> Unit
              -> R
            -> respo.schema/Component
            :generics OptionValue R
        'css-message $ %{} 'CodeEntry
          :code $ quote $ defstyle css-message
            {} $ |$0 $ {} (:position :absolute) (:right 8) (:height 32) (:line-height |32px) (:font-size 14)
              :background-color $ hsl 0 0 100
              :border-style :solid
              :border-width |1px
              :border-radius |6px
              :border-color $ hsl 200 50 90
              :color $ hsl 0 0 60
              :padding "|0 16px"
              :min-width 64
              :text-align :left
              :overflow :hidden
              :text-overflow :ellipsis
              :white-space :nowrap
              :max-width 320
              :cursor :pointer
              :transition-duration |400ms
              :box-shadow $ str "|0px 0px 4px " $ hsl 0 0 10 0.1
          :schema $ quote String
        'effect-fade $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-fade (message idx bottom?) (action el *local)
            let
                dy $ if bottom? 0 $ * idx 40
              match action
                :mount $ let
                    element $ browser/element-host el
                  browser/element-set-style! element |transform $ str "|translate(60px," dy "|px)"
                  browser/element-set-style! element |opacity |0
                  browser/set-timeout!
                    fn ()
                      browser/element-set-style! element |transform $ str "|translate(0px," dy "|px)"
                      browser/element-set-style! element |opacity |1
                      browser/element-set-style! element |zIndex |-1
                    , 10
                :unmount $ let
                    element $ browser/element-host el
                    cloned $ element .clone-node true
                    parent $ browser/element-host $ element :parent-element
                  parent .append-child! cloned
                  browser/set-timeout!
                    fn ()
                      browser/element-set-style! cloned |transform $ str "|translate(60px," dy "|px)"
                      browser/element-set-style! cloned |opacity |0
                    , 10
                  browser/set-timeout!
                    fn () $ cloned .remove!
                    , 400
                _ nil
          :schema $ quote $ Fn MessageValue Number Bool (-> respo.schema/Effect) (:generics MessageValue) (:features :js-ffi)
        'message-style-of $ %{} 'CodeEntry
          :doc "|读取真实消息边界，保留缺省/nil 样式为空 Map，并校验键为 Tag、值为 StyleValue 或 Option StyleValue。"
          :code $ quote $ defn message-style-of (message)
            match (get message :style)
              (:some style)
                match (js-nullish->option style)
                  (:some present)
                    decode-map-as present $ Map Tag respo-ui.schema/InlineStyleValue
                  (:none) ({})
              (:none) ({})
          :schema $ quote $ Fn (Map Tag MessageValue)
            -> $ Map Tag respo-ui.schema/InlineStyleValue
            :generics MessageValue
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |checked-inline-style-values)
            :code $ quote $ do
              let
                  style $ {} (:opacity 0.5) (:color |red) (:border-color None)
                    :outline-color $ Some :blue
                assert= style $ message-style-of $ {} (:style style)
              assert= ({})
                message-style-of $ {} $ :style
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
            :tags $ #{} :unit
        'message-text-of $ %{} 'CodeEntry (:doc "|读取消息文本，非字符串值按显示文本转换。")
          :code $ quote $ defn message-text-of (message)
            match (get message :text)
              (:some text)
                if (nil? text) | $ match (try-decode-map-as text String)
                  (:ok s) s
                  (:err _) (str text)
              (:none) |
          :schema $ quote $ Fn (Map Tag MessageValue) (-> String) (:generics MessageValue) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |normalizes-text-values)
            :code $ quote $ do
              assert= |hello $ message-text-of $ {} (:text |hello)
              assert= | $ message-text-of $ {}
                :text $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              assert= | $ message-text-of $ {}
              assert= |42 $ message-text-of $ {} (:text 42)
            :tags $ #{} :unit
        'with-present $ %{} 'CodeEntry
          :doc "|Add k when the value is present and not nil; otherwise keep the map, so a removal payload only carries the fields the message has."
          :code $ quote $ defn with-present (m k value-option)
            match value-option
              (:some value)
                if (nil? value) m $ assoc m k value
              (:none) m
          :schema $ quote $ Fn (Map Tag V) Tag (Option V)
            -> $ Map Tag V
            :generics V
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |skips-none-and-nil-values)
            :code $ quote $ let
                base $ decode-map-as
                  {} $ :a 1
                  Map Tag Dynamic
              assert= base $ with-present base :id None
              assert= base $ with-present base :id $ Some
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              assert= (assoc base :id 0)
                with-present base :id $ Some 0
              assert= (assoc base :id false)
                with-present base :id $ Some false
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.comp.message $ :require
          respo.core :refer $ defcomp div <> span defeffect
          respo-ui.core :as ui
          respo.util.format :refer $ hsl
          respo-message.schema :as schema
          respo.css :refer $ defstyle
          js-ffi.browser :as browser
          respo-message.comp.messages :refer $ message-time
    'respo-message.comp.messages $ %{} 'FileEntry
      :defs $ {}
        'comp-messages $ %{} 'CodeEntry
          :doc "|Respo component that renders a list of toast messages. Pass messages map, options (with :bottom? flag for positioning), and on-remove! callback. Messages are auto-sorted by time (newest first) and rendered at fixed position (top-right or bottom-right)."
          :code $ quote $ defcomp comp-messages (messages options on-remove!)
            let
                bottom? $ match (get options :bottom?)
                  (:some value)
                    match (try-decode-map-as value Bool)
                      (:ok b) b
                      (:err _) false
                  (:none) false
              keyed->
                {} $ :style $ if bottom?
                  {} (:position :fixed) (:bottom 0) (:right 0)
                  {} (:position :fixed) (:top 0) (:right 0)
                -> (message-entries messages)
                  sort $ fn (message m)
                    - (message-time m) (message-time message)
                  map-indexed $ fn (idx message)
                    keyed-component
                      read-coord-key $ match (get message :id)
                        (:some id)
                          match (try-decode-map-as id respo.schema/CoordKey)
                            (:ok k) k
                            (:err _)
                              match
                                try-decode-map-as id $ Option String
                                (:ok opt)
                                  match opt
                                    (:some s) s
                                    (:none) |
                                (:err _)
                                  match id
                                    (Bool b) (if b id |)
                                    _ id
                        (:none) |
                      comp-message idx message options on-remove!
          :examples $ []
            quote $ respo-message.comp.messages/comp-messages ({})
              {} $ :bottom? true
              fn (info d!) &unit
            quote $ respo-message.comp.messages/comp-messages ({})
              {} $ :bottom? false
              fn (info d!) &unit
          :schema $ quote $ Fn (Map String Entry) (Map Tag OptionValue)
            Fn (Map Tag schema/MessageField)
              Fn *dispatch-op $ -> Unit
              -> R
            -> respo.schema/Component
            :generics Entry OptionValue R
            :open :decode
        'comp-messages-typed $ %{} 'CodeEntry
          :doc "|Typed Respo component that renders toast messages and delivers a nominal RemoveEvent (with typed :index, :time, :id, :token) to on-remove!."
          :code $ quote $ defcomp comp-messages-typed (messages options on-remove!)
            comp-messages messages options $ fn (info d!)
              on-remove! (decode-remove-event info) d!
          :examples $ [] $ quote
            respo-message.comp.messages/comp-messages-typed ({})
              {} $ :bottom? false
              fn (event d!) &unit
          :schema $ quote $ Fn (Map String Entry) (Map Tag OptionValue)
            Fn schema/RemoveEvent
              Fn *dispatch-op $ -> Unit
              -> R
            -> respo.schema/Component
            :generics Entry OptionValue R
        'decode-message-entry $ %{} 'CodeEntry (:doc "|Validate one message entry map.")
          :code $ quote $ defn decode-message-entry (message)
            match
              try-decode-map-as message $ Map Tag schema/MessageField
              (:ok decoded) decoded
              (:err reason)
                raise $ str "|respo-message expected each message as a map: " reason
          :schema $ quote $ Fn Entry
            -> $ Map Tag schema/MessageField
            :generics Entry
          :tags $ #{} :internal
        'decode-optional-string $ %{} 'CodeEntry
          :doc "|Decode an optional MessageField into Option String without unsafe coercion."
          :code $ quote $ defn decode-optional-string (opt-field)
            match opt-field
              (:some v)
                match (try-decode-map-as v String)
                  (:ok s) (Some s)
                  (:err _)
                    match
                      try-decode-map-as v $ Option String
                      (:ok opt) opt
                      (:err _) None
              (:none) None
          :schema $ quote $ Fn (Option schema/MessageField)
            -> $ Option String
          :tags $ #{} :internal
        'decode-remove-event $ %{} 'CodeEntry
          :doc "|Decode a raw message removal payload map into a typed RemoveEvent struct."
          :code $ quote $ defn decode-remove-event (info)
            let
                idx $ match (get info :index)
                  (:some v)
                    match (try-decode-map-as v Number)
                      (:ok n) n
                      (:err _) 0
                  (:none) 0
                ts $ message-time info
                id $ decode-optional-string $ get info :id
                tok $ decode-optional-string $ get info :token
              schema/RemoveEvent :index idx :time ts :id id :token tok
          :schema $ quote $ Fn (Map Tag schema/MessageField) (-> schema/RemoveEvent)
          :tests $ []
            %{} 'TestEntry (:name |decodes-typed-id-and-token)
              :code $ quote $ let
                  raw $ decode-map-as
                    {} (:index 2) (:time 1234) (:id |msg-1) (:token |tok-1)
                    Map Tag schema/MessageField
                  ev $ decode-remove-event raw
                assert= 2 $ :index ev
                assert= 1234 $ :time ev
                assert= (Some |msg-1) (:id ev)
                assert= (Some |tok-1) (:token ev)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |handles-option-missing-and-legacy-fields)
              :code $ quote $ let
                  with-opt $ decode-map-as
                    {} (:index 0) (:time 50)
                      :id $ Some |opt-id
                      :token None
                    Map Tag schema/MessageField
                  ev-opt $ decode-remove-event with-opt
                  legacy $ decode-map-as
                    {} (:id false) (:token 99)
                    Map Tag schema/MessageField
                  ev-legacy $ decode-remove-event legacy
                assert= (Some |opt-id) (:id ev-opt)
                assert= None $ :token ev-opt
                assert= 0 $ :index ev-legacy
                assert= 0 $ :time ev-legacy
                assert= None $ :id ev-legacy
                assert= None $ :token ev-legacy
              :tags $ #{} :unit
        'message-entries $ %{} 'CodeEntry (:doc "|去重并校验消息条目为 map。")
          :code $ quote $ defn message-entries (messages)
            .to-list $ .to-set $ map (&map:vals messages)
              fn (message)
                fn-type $ Fn Entry $ -> (Map Tag schema/MessageField)
                decode-message-entry message
          :schema $ quote $ Fn (Map String Entry)
            -> $ List $ Map Tag schema/MessageField
            :generics Entry
          :tests $ [] $ %{} 'TestEntry (:name |deduplicates-equal-messages)
            :code $ quote $ assert= 2
              .len $ message-entries $ {}
                |first $ {} (:id 1) (:text |same)
                |duplicate $ {} (:id 1) (:text |same)
                |other $ {} (:id 2) (:text |other)
            :tags $ #{} :unit
        'message-time $ %{} 'CodeEntry (:doc "|读取消息时间用于排序，缺失或非数字时为 0。")
          :code $ quote $ defn message-time (message)
            match (get message :time)
              (:some t)
                match (try-decode-map-as t Number)
                  (:ok n) n
                  (:err _) 0
              (:none) 0
          :schema $ quote $ Fn (Map Tag MessageValue) (-> Number) (:generics MessageValue)
          :tests $ [] $ %{} 'TestEntry (:name |defaults-non-numeric-time-to-zero)
            :code $ quote $ do
              assert= 42 $ message-time $ {} (:time 42)
              assert= 0 $ message-time $ {}
                :time $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              assert= 0 $ message-time $ {} (:time |bad)
              assert= 0 $ message-time $ {}
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.comp.messages $ :require
          respo.core :refer $ defcomp keyed-> keyed-component div span <>
          respo-message.comp.message :refer $ comp-message
          respo.util.list :refer $ read-coord-key
          respo-message.schema :as schema
    'respo-message.config $ %{} 'FileEntry
      :defs $ {}
        'cdn? $ %{} 'CodeEntry
          :code $ quote $ def cdn? (detect-cdn?)
          :schema $ quote Bool
        'detect-cdn? $ %{} 'CodeEntry
          :code $ quote $ defn detect-cdn? ()
            cond
                calcit.js/exists? js/window
                , false
              (calcit.js/exists? js/process) (&= |true js/process.env.cdn)
              true false
          :schema $ quote $ Fn (-> Bool) (:features :js-ffi)
        'detect-dev? $ %{} 'CodeEntry
          :code $ quote $ defn detect-dev? ()
            let
                debug? false
              cond
                  calcit.js/exists? js/window
                  , debug?
                (calcit.js/exists? js/process)
                  not $ &= |true js/process.env.release
                true true
          :schema $ quote $ Fn (-> Bool) (:features :js-ffi)
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev? (detect-dev?)
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |http://cdn.tiye.me/respo-message/) (:title |Message) (:icon |http://cdn.tiye.me/logo/respo.png) (:storage-key |respo-message)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.config
    'respo-message.core $ %{} 'FileEntry
      :defs $ {}
        'ToastHook $ %{} 'CodeEntry
          :doc "|Stateful toast/message notification plugin returned by use-toast and use-messages, implementing respo.hooks/RespoPlugin (.ui) and ToastHookOps."
          :code $ quote $ defstruct ToastHook (:impls RespoPlugin ToastHookOps)
            :slot $ StateSlot $ List ToastItem
            :seq-ref $ EphemeralRef Number
            :options ToastOptions
          :schema $ quote StructDef
        'ToastHook-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl ToastHook RespoPlugin
            .ui $ fn (self)
              comp-toast-stack
                .get $ :slot self
                :options self
                fn (toast-id d!)
                  fn-type $ Fn String
                    Fn *dispatch-op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  remove-toast-slot! (:slot self) toast-id d!
          :schema $ quote Impl
        'ToastHook-ToastHookOps $ %{} 'CodeEntry
          :code $ quote $ defimpl ToastHook ToastHookOps
            .items $ fn (self)
              .get $ :slot self
            .count $ fn (self)
              count $ .get $ :slot self
            .toast-count $ fn (self)
              count $ .get $ :slot self
            .push! $ fn (self item d!)
              push-toast-slot! (:slot self)
                :max-items $ :options self
                , item d!
            .info! $ fn (self text d!)
              push-toast-slot! (:slot self)
                :max-items $ :options self
                next-seq-toast-item! (:slot self) (:seq-ref self) :info text
                , d!
            .warn! $ fn (self text d!)
              push-toast-slot! (:slot self)
                :max-items $ :options self
                next-seq-toast-item! (:slot self) (:seq-ref self) :warn text
                , d!
            .error! $ fn (self text d!)
              push-toast-slot! (:slot self)
                :max-items $ :options self
                next-seq-toast-item! (:slot self) (:seq-ref self) :error text
                , d!
            .remove! $ fn (self toast-id d!)
              remove-toast-slot! (:slot self) toast-id d!
            .clear! $ fn (self d!)
              clear-toast-slot! (:slot self) d!
          :schema $ quote Impl
        'ToastHookOps $ %{} 'CodeEntry
          :doc "|Polymorphic operations exposed by ToastHook for reading, pushing, removing, and clearing toast notifications."
          :code $ quote $ deftrait ToastHookOps
            .items $ Fn Self $ -> (List respo-message.core/ToastItem)
            .count $ Fn Self $ -> Number
            .toast-count $ Fn Self $ -> Number
            .push! $ Fn Self respo-message.core/ToastItem
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .info! $ Fn Self String
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .warn! $ Fn Self String
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .error! $ Fn Self String
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .remove! $ Fn Self String
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .clear! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
          :schema $ quote Trait
        'ToastItem $ %{} 'CodeEntry
          :doc "|Nominal toast notification entry managed by ToastHook."
          :code $ quote $ defstruct ToastItem (:id String) (:text String) (:kind Tag) (:created-at Number)
          :examples $ [] $ quote
            assert= |Hello $ :text $ respo-message.core/ToastItem :id |t-1 :text |Hello :kind :info :created-at 1
          :schema $ quote StructDef
        'ToastOptions $ %{} 'CodeEntry
          :doc "|Configuration options for use-toast / use-messages: :bottom? (default false = top), :right? (default true = right), and :max-items (default 5)."
          :code $ quote $ defstruct ToastOptions (:impls Emptyable ToastOptionsOps) (:bottom? Bool) (:right? Bool) (:max-items Number)
          :schema $ quote StructDef
        'ToastOptions-Emptyable $ %{} 'CodeEntry
          :code $ quote $ defimpl ToastOptions Emptyable
            .empty $ fn (_self) (ToastOptions :bottom? false :right? true :max-items 5)
          :schema $ quote Impl
        'ToastOptions-ToastOptionsOps $ %{} 'CodeEntry
          :code $ quote $ defimpl ToastOptions ToastOptionsOps
            .with-bottom $ fn (self bottom?) (.assoc self :bottom? bottom?)
            .with-right $ fn (self right?) (.assoc self :right? right?)
            .with-max-items $ fn (self max-items)
              .assoc self :max-items $ if (> max-items 0) max-items 1
          :schema $ quote Impl
        'ToastOptionsOps $ %{} 'CodeEntry
          :doc "|Fluent builder methods for configuring ToastOptions."
          :code $ quote $ deftrait ToastOptionsOps
            .with-bottom $ Fn Self Bool $ -> Self
            .with-right $ Fn Self Bool $ -> Self
            .with-max-items $ Fn Self Number $ -> Self
          :schema $ quote Trait
        'clear-toast-slot! $ %{} 'CodeEntry
          :code $ quote $ defn clear-toast-slot! (slot d!)
            .set! slot ([]) d!
          :schema $ quote $ Fn
            StateSlot $ List ToastItem
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :state
        'comp-toast-item $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-toast-item (idx item opts on-remove!)
            let
                bottom? $ :bottom? opts
                right? $ :right? opts
                edge-style $ if right?
                  {} $ :right |8px
                  {} $ :left |8px
                offset-style $ if bottom?
                  {} $ :bottom $ str
                    + 8 $ * idx 40
                    , |px
                  {} (:top |8px)
                    :transform $ str "|translate(0," (* idx 40) "|px)"
              div
                {}
                  :class-name $ toast-kind-class $ :kind item
                  :style $ merge edge-style offset-style
                  :on-click $ fn (_e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                    on-remove! (:id item) d!
                <> $ :text item
          :schema $ quote $ Fn Number ToastItem ToastOptions
            Fn String
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            -> respo.schema/Component
        'comp-toast-stack $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-toast-stack (items opts on-remove!)
            let
                bottom? $ :bottom? opts
                right? $ :right? opts
                ordered $ reverse items
                container-style $ if bottom?
                  if right?
                    {} (:position :fixed) (:z-index |999) (:bottom 0) (:right 0)
                    {} (:position :fixed) (:z-index |999) (:bottom 0) (:left 0)
                  if right?
                    {} (:position :fixed) (:z-index |999) (:top 0) (:right 0)
                    {} (:position :fixed) (:z-index |999) (:top 0) (:left 0)
              keyed->
                {} $ :style container-style
                map-indexed ordered $ fn (idx item)
                  keyed-component (:id item) (comp-toast-item idx item opts on-remove!)
          :schema $ quote $ Fn (List ToastItem) ToastOptions
            Fn String
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            -> respo.schema/Component
        'css-toast-error $ %{} 'CodeEntry
          :code $ quote $ defstyle css-toast-error
            {} $ |$0 $ {}
              :border-color $ hsl 0 78 78
              :background-color $ hsl 0 100 98
              :color $ hsl 0 70 36
          :schema $ quote String
        'css-toast-info $ %{} 'CodeEntry
          :code $ quote $ defstyle css-toast-info
            {} $ |$0 $ {}
              :border-color $ hsl 205 75 78
              :background-color $ hsl 205 100 98
              :color $ hsl 208 65 32
          :schema $ quote String
        'css-toast-item $ %{} 'CodeEntry
          :code $ quote $ defstyle css-toast-item
            {} $ |$0 $ {} (:position :absolute) (:height 32) (:line-height |32px) (:font-size 14)
              :background-color $ hsl 0 0 100
              :border-style :solid
              :border-width |1px
              :border-radius |6px
              :border-color $ hsl 200 50 90
              :color $ hsl 0 0 40
              :padding "|0 16px"
              :min-width 64
              :text-align :left
              :overflow :hidden
              :text-overflow :ellipsis
              :white-space :nowrap
              :max-width 320
              :cursor :pointer
              :transition-duration |240ms
              :box-shadow $ str "|0px 2px 6px " $ hsl 0 0 10 0.12
          :schema $ quote String
        'css-toast-warn $ %{} 'CodeEntry
          :code $ quote $ defstyle css-toast-warn
            {} $ |$0 $ {}
              :border-color $ hsl 38 85 72
              :background-color $ hsl 42 100 97
              :color $ hsl 30 80 30
          :schema $ quote String
        'max-toast-seq $ %{} 'CodeEntry
          :code $ quote $ defn max-toast-seq (items)
            foldl items 0 $ fn (acc item)
              let
                  t $ :created-at item
                if (> t acc) t acc
          :schema $ quote $ Fn (List ToastItem) (-> Number)
        'next-seq-toast-item! $ %{} 'CodeEntry
          :doc "|Allocate the next deterministic sequence number in seq-ref and construct a ToastItem."
          :code $ quote $ defn next-seq-toast-item! (slot seq-ref kind text)
            let
                current-seq $ .get-ref seq-ref
                persisted-max $ max-toast-seq $ .get slot
                base-seq $ if (> persisted-max current-seq) persisted-max current-seq
                next-seq $ + base-seq 1
              .set-ref! seq-ref next-seq
              ToastItem :id (str |toast- next-seq) :text text :kind kind :created-at next-seq
          :schema $ quote $ Fn
            StateSlot $ List ToastItem
            EphemeralRef Number
            , Tag String (-> ToastItem) (:features :state)
        'push-toast-slot! $ %{} 'CodeEntry
          :code $ quote $ defn push-toast-slot! (slot max-items item d!)
            .update! slot
              fn (items)
                fn-type $ Fn (List ToastItem)
                  -> $ List ToastItem
                trim-toast-items (append items item) max-items
              , d!
          :schema $ quote $ Fn
            StateSlot $ List ToastItem
            , Number ToastItem
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
        'remove-toast-slot! $ %{} 'CodeEntry
          :code $ quote $ defn remove-toast-slot! (slot toast-id d!)
            .update! slot
              fn (items)
                fn-type $ Fn (List ToastItem)
                  -> $ List ToastItem
                filter items $ fn (item)
                  not $ = (:id item) toast-id
              , d!
          :schema $ quote $ Fn
            StateSlot $ List ToastItem
            , String
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
        'toast-count $ %{} 'CodeEntry
          :doc "|Read active toast count polymorphically through ToastHookOps (.count)."
          :code $ quote $ defn toast-count (hook) (.count hook)
          :schema $ quote $ Fn H (-> Number) (:generics H)
            :where $ H ToastHookOps
        'toast-kind-class $ %{} 'CodeEntry
          :code $ quote $ defn toast-kind-class (kind)
            cond
                = kind :info
                str-spaced css-toast-item css-toast-info
              (= kind :warn) (str-spaced css-toast-item css-toast-warn)
              (= kind :error) (str-spaced css-toast-item css-toast-error)
              true css-toast-item
          :schema $ quote $ Fn Tag (-> String)
        'toast-options $ %{} 'CodeEntry
          :doc "|Create default ToastOptions (:bottom? false, :right? true, :max-items 5)."
          :code $ quote $ defn toast-options () (ToastOptions :bottom? false :right? true :max-items 5)
          :examples $ []
            quote $ assert= 5 $ :max-items (respo-message.core/toast-options)
            quote $ assert= false $ :bottom? (respo-message.core/toast-options)
          :schema $ quote $ Fn (-> ToastOptions)
          :tests $ [] $ %{} 'TestEntry (:name |emptyable-and-builder-options)
            :code $ quote $ let
                reset-empty $ fn (x)
                  fn-type $ Fn T (-> T) (:generics T)
                    :where $ T Emptyable
                  .empty x
                defaults $ toast-options
                custom $ -> defaults (.with-bottom true) (.with-right false) (.with-max-items 3)
                clamped $ .with-max-items defaults 0
              assert= false $ :bottom? defaults
              assert= true $ :right? defaults
              assert= 5 $ :max-items defaults
              assert= true $ :bottom? custom
              assert= false $ :right? custom
              assert= 3 $ :max-items custom
              assert= 1 $ :max-items clamped
              assert= defaults $ reset-empty custom
            :tags $ #{} :unit
        'trim-toast-items $ %{} 'CodeEntry
          :doc "|Trim oldest toast items from the front of the list when exceeding max-items."
          :code $ quote $ defn trim-toast-items (items max-items)
            if (<= max-items 0) ([])
              let
                  total $ count items
                if (> total max-items)
                  drop items $ - total max-items
                  , items
          :schema $ quote $ Fn (List ToastItem) Number
            -> $ List ToastItem
        'use-messages $ %{} 'CodeEntry
          :doc "|Alias for use-toast: create a stateful ToastHook at `states` configured by `opts`."
          :code $ quote $ defn use-messages (states opts) (use-toast states opts)
          :examples $ [] $ quote
            assert= 0 $ count $ :value
              :slot $ respo-message.core/use-messages ({}) (respo-message.core/toast-options)
          :schema $ quote $ Fn StateInput ToastOptions (-> ToastHook) (:generics StateInput)
          :tests $ [] $ %{} 'TestEntry (:name |alias-matches-use-toast)
            :code $ quote $ do (clear-all-ephemeral-refs!)
              let
                  sandbox $ make-hook-sandbox
                  d! $ .dispatcher sandbox
                  m0 $ use-messages
                    >> (.states sandbox) :msgs
                    toast-options
                assert= 0 $ toast-count m0
                .info! m0 "|Hello messages" d!
                let
                    m1 $ use-messages
                      >> (.states sandbox) :msgs
                      toast-options
                  assert= 1 $ toast-count m1
                  assert= :comp-toast-stack $ :name $ .ui m1
                  .remove! m1 |toast-1 d!
                let
                    m2 $ use-messages
                      >> (.states sandbox) :msgs
                      toast-options
                  assert= 0 $ toast-count m2
              clear-all-ephemeral-refs!
            :tags $ #{} :unit
        'use-toast $ %{} 'CodeEntry
          :doc "|Create a stateful ToastHook at `states` configured by `opts`, implementing respo.hooks/RespoPlugin (.ui) and ToastHookOps (.items, .count, .push!, .info!, .warn!, .error!, .remove!, .clear!)."
          :code $ quote $ defn use-toast (states opts)
            let
                slot $ use-state states (List ToastItem) ([])
                seq-ref $ use-ref (>> states :toast-seq) 0
              ToastHook :slot slot :seq-ref seq-ref :options opts
          :examples $ [] $ quote
            assert= 0 $ count $ :value
              :slot $ respo-message.core/use-toast ({}) (respo-message.core/toast-options)
          :schema $ quote $ Fn StateInput ToastOptions (-> ToastHook) (:generics StateInput)
          :tests $ [] $ %{} 'TestEntry
            :name |lifecycle-trimming-polymorphic-plugin-and-persisted-restore
            :code $ quote $ do (clear-all-ephemeral-refs!)
              let
                  sandbox $ make-hook-sandbox
                  d! $ .dispatcher sandbox
                  render-plugin $ fn (p)
                    fn-type $ Fn P (-> respo.schema/Component) (:generics P)
                      :where $ P RespoPlugin
                      :features :io :state
                    .ui p
                  count-of $ fn (h)
                    fn-type $ Fn H (-> Number) (:generics H)
                      :where $ H ToastHookOps
                    .count h
                  opts $ -> (toast-options) (.with-bottom true) (.with-right false) (.with-max-items 3)
                  t0 $ use-toast
                    >> (.states sandbox) :toasts
                    , opts
                assert= ([]) (.items t0)
                assert= 0 $ count-of t0
                assert= 0 $ .toast-count t0
                assert= :comp-toast-stack $ :name $ render-plugin t0
                .info! t0 "|Saved profile" d!
                let
                    t1 $ use-toast
                      >> (.states sandbox) :toasts
                      , opts
                  assert= 1 $ count-of t1
                  assert=
                    [] $ ToastItem :id |toast-1 :text "|Saved profile" :kind :info :created-at 1
                    .items t1
                  .warn! t1 "|Quota at 85%" d!
                let
                    t2 $ use-toast
                      >> (.states sandbox) :toasts
                      , opts
                  assert= 2 $ count-of t2
                  .error! t2 "|Network timeout" d!
                let
                    t3 $ use-toast
                      >> (.states sandbox) :toasts
                      , opts
                    ids3 $ map (.items t3)
                      fn (item)
                        fn-type $ Fn ToastItem $ -> String
                        :id item
                    kinds3 $ map (.items t3)
                      fn (item)
                        fn-type $ Fn ToastItem $ -> Tag
                        :kind item
                  assert= 3 $ count-of t3
                  assert= ([] |toast-1 |toast-2 |toast-3) ids3
                  assert= ([] :info :warn :error) kinds3
                  .push! t3
                    ToastItem :id |custom-4 :text "|Custom notice" :kind :custom :created-at 4
                    , d!
                let
                    t4 $ use-toast
                      >> (.states sandbox) :toasts
                      , opts
                    ids4 $ map (.items t4)
                      fn (item)
                        fn-type $ Fn ToastItem $ -> String
                        :id item
                  assert= 3 $ count-of t4
                  assert= ([] |toast-2 |toast-3 |custom-4) ids4
                  .remove! t4 |toast-3 d!
                let
                    t5 $ use-toast
                      >> (.states sandbox) :toasts
                      , opts
                    ids5 $ map (.items t5)
                      fn (item)
                        fn-type $ Fn ToastItem $ -> String
                        :id item
                  assert= 2 $ count-of t5
                  assert= ([] |toast-2 |custom-4) ids5
                  .info! t5 "|After custom" d!
                let
                    t6 $ use-toast
                      >> (.states sandbox) :toasts
                      , opts
                    ids6 $ map (.items t6)
                      fn (item)
                        fn-type $ Fn ToastItem $ -> String
                        :id item
                  assert= ([] |toast-2 |custom-4 |toast-5) ids6
                  assert= :comp-toast-stack $ :name $ render-plugin t6
                  .clear! t6 d!
                let
                    t7 $ use-toast
                      >> (.states sandbox) :toasts
                      , opts
                  assert= 0 $ count-of t7
                  assert= ([]) (.items t7)
              clear-all-ephemeral-refs!
              let
                  seeded $ {} $ :toasts
                    {} $ :data $ []
                      {} (:id |toast-10) (:text |Restored) (:kind :info) (:created-at 10)
                  restored-box $ make-hook-sandbox-with seeded
                  rd! $ .dispatcher restored-box
                  rt0 $ use-toast
                    >> (.states restored-box) :toasts
                    toast-options
                assert= 1 $ toast-count rt0
                assert=
                  [] $ ToastItem :id |toast-10 :text |Restored :kind :info :created-at 10
                  .items rt0
                .warn! rt0 "|Next after restore" rd!
                let
                    rt1 $ use-toast
                      >> (.states restored-box) :toasts
                      toast-options
                    rids $ map (.items rt1)
                      fn (item)
                        fn-type $ Fn ToastItem $ -> String
                        :id item
                  assert= ([] |toast-10 |toast-11) rids
              clear-all-ephemeral-refs!
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.core $ :require
          respo.core :refer $ defcomp keyed-> keyed-component div span <> >>
          respo.css :refer $ defstyle
          respo.util.format :refer $ hsl
          respo.hooks :refer $ RespoPlugin StateSlot StateSlotOps EphemeralRef EphemeralRefOps HookSandboxOps use-state use-ref make-hook-sandbox make-hook-sandbox-with clear-all-ephemeral-refs!
    'respo-message.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store schema/store
          :schema $ quote $ Ref schema/Store
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            let
                op-id $ generate-id!
                op-time $ shared/now-ms
              reset! *store $ next-store-of op op-id op-time
              render-app! render!
              , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            render-app! render!
            browser/set-timeout!
              fn () $ dispatch! $ schema/Op :message/create
                {} $ :text $
                  js-cast lorem-ipsum/loremIpsum $ Fn $ -> String
              , 0
            println "|app started!"
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            .unwrap $ dom/query-selector |.app
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'next-store-of $ %{} 'CodeEntry
          :code $ quote $ defn next-store-of (op op-id op-time)
            let
                store @*store
                apply-action $ fn (action payload)
                  fn-type $ Fn Tag (Map Tag schema/MessageField) (-> schema/Store)
                  .assoc store :messages $ update-messages (:messages store) action payload op-id op-time
              match op
                (:message/create payload) (apply-action action/create payload)
                (:message/remove-one payload) (apply-action action/remove-one payload)
                (:message/clear)
                  apply-action action/clear $ {}
                (:states cursor state)
                  .assoc store :states $ as-states-map $ respo.cursor/update-state-tree (:states store) cursor state
                _ $ do (eprintln "|Unhandled operation:" op) store
          :schema $ quote $ Fn schema/Op String Number (-> schema/Store) (:features :io :js-ffi :state)
          :tests $ []
            %{} 'TestEntry (:name |clear-without-payload)
              :code $ quote $ assert= ({})
                :messages $ next-store-of (schema/Op :message/clear) |id-clear 1
              :tags $ #{} :fast :unit
            %{} 'TestEntry (:name |create-with-payload)
              :code $ quote $ let
                  store $ next-store-of
                    schema/Op :message/create $ {} $ :text |Hello
                    , |id-1 123
                assert= (Some |Hello)
                  match
                    get (:messages store) |id-1
                    (:some msg) (get msg :text)
                    (:none) None
              :tags $ #{} :fast :unit
            %{} 'TestEntry (:name |typed-remove-one)
              :code $ quote $ let
                  original @*store
                  seeded $ next-store-of
                    schema/Op :message/create $ {} (:text |Hello) (:token |remove-me)
                    , |id-message 1
                reset! *store seeded
                let
                    result $ next-store-of
                      schema/Op :message/remove-one $ {} $ :token |remove-me
                      , |id-remove 2
                  reset! *store original
                  assert= ({}) (:messages result)
              :tags $ #{} :fast :unit
            %{} 'TestEntry (:name |typed-states)
              :code $ quote $ assert= (Some false)
                respo.cursor/get-state-at
                  :states $ next-store-of
                    schema/Op :states ([] :panel) false
                    , |id-states 1
                  [] :panel :data
              :tags $ #{} :fast :unit
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (clear-cache!) (render-app! render!) (println "|Code update.")
            dispatch! $ schema/Op :message/create $ {}
              :text $
                js-cast lorem-ipsum/loremIpsum $ Fn $ -> String
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! (renderer)
            renderer (mount-target) (comp-container @*store)
              fn (op) (dispatch! op)
          :schema $ quote $ Fn
            Fn (JsNullish respo.dom/DomElement) respo.schema/Component
              Fn schema/Op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :js-ffi :state
            -> Unit
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.main $ :require
          respo.core :refer $ render! clear-cache! as-states-map
          respo.cursor :refer $ update-states
          respo.util.format :refer $ mute-element
          respo-message.comp.container :refer $ comp-container
          respo-message.schema :as schema
          |lorem-ipsum :as lorem-ipsum
          respo-message.updater :refer $ update-messages
          respo-message.action :as action
          respo-message.config :as config
          js-ffi.browser :as browser
          js-ffi.shared :as shared
          respo.ffi.browser :as dom
    'respo-message.schema $ %{} 'FileEntry
      :defs $ {}
        'MessageField $ %{} 'CodeEntry
          :code $ quote $ defunion MessageField Bool Number String Tag (List MessageField) (Map Tag respo-ui.schema/InlineStyleValue) (Option String)
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry
          :doc "|Dispatch Op of the message demo, bound to the :dispatch-op type slot. Message actions carry an optional payload map; :states carries the Respo cursor update."
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) StateValue
            :message/create $ Map Tag MessageField
            :message/clear
            :message/remove-one $ Map Tag MessageField
          :examples $ [] $ quote (respo-message.schema/Op :message/clear)
          :schema $ quote EnumDef
        'RemoveEvent $ %{} 'CodeEntry
          :doc "|Typed message removal event passed to comp-messages-typed callbacks."
          :code $ quote $ defstruct RemoveEvent (:index Number) (:time Number)
            :id $ Option String
            :token $ Option String
          :schema $ quote StructDef
        'StateValue $ %{} 'CodeEntry
          :doc "|Recursive cursor values used by the message demo (including ToastItem)."
          :code $ quote $ defunion StateValue Bool Number String Tag ToastItem (List StateValue) (Map respo.schema/CoordKey StateValue) (Option StateValue)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :messages $ Map respo.schema/CoordKey $ Map Tag MessageField
            :states respo.schema/States
          :schema $ quote StructDef
        'default-message $ %{} 'CodeEntry
          :code $ quote $ defn default-message ()
            decode-map-as
              {} (:id None) (:token None) (:text |) (:time 0)
                :style $ {}
              Map Tag respo-message.schema/MessageField
          :schema $ quote $ Fn
            -> $ Map Tag MessageField
        'make-states-op $ %{} 'CodeEntry
          :doc "|Construct a demo Op :states action for respo.hooks/bind-states-op."
          :code $ quote $ defn make-states-op (cursor next-state) (Op :states cursor next-state)
          :examples $ [] $ quote
            respo-message.schema/make-states-op ([] :toasts) ([])
          :schema $ quote $ Fn (List respo.schema/CoordKey) StateValue (-> Op)
        'message $ %{} 'CodeEntry
          :doc "|Schema definition for a message object. Contains :id (auto-generated), :token (optional user-defined), :text (message content), :time (creation timestamp), and :style (custom CSS styles)."
          :code $ quote $ def message
            decode-map-as
              {} (:id None) (:token None) (:text |) (:time 0)
                :style $ {}
              Map Tag MessageField
          :examples $ []
            quote $ merge respo-message.schema/message $ {} (:text |Hello) (:token |msg-1)
            quote $ merge respo-message.schema/message $ {} (:text "|Error occurred")
              :style $ {} $ :background-color (respo.util.format/hsl 0 80 60)
          :schema $ quote $ Map Tag MessageField
        'store $ %{} 'CodeEntry
          :doc "|Schema definition for the message store. Contains :messages (hashmap of messages by id) and :states (component states storage)."
          :code $ quote $ def store
            Store :messages ({}) :states $ {}
          :examples $ []
            quote $ assert= true $ empty? (:messages respo-message.schema/store)
            quote $ .assoc respo-message.schema/store :messages $ {}
              |msg-1 $ merge respo-message.schema/message $ {} (:text |Hello)
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.schema $ :require
          respo-message.core :refer $ ToastItem
    'respo-message.updater $ %{} 'FileEntry
      :defs $ {} $ 'update-messages
        %{} 'CodeEntry
          :doc "|Updater function that processes message actions and updates the messages state. Handles create, clear, and remove-one operations. Should be called from your main updater when action/message-action? returns true."
          :code $ quote $ defn update-messages (messages op op-data op-id op-time)
            cond
                &= op action/clear
                {}
              (&= op action/create)
                .assoc messages op-id $ ->
                  &merge (schema/default-message)
                    decode-map-as op-data $ Map Tag schema/MessageField
                  .assoc :id op-id
                  .assoc :time op-time
              (&= op action/remove-one)
                let
                    data $ match
                      try-decode-map-as op-data $ Map Tag schema/MessageField
                      (:ok m) m
                      (:err _) (raise "|respo-message expected a removal payload map")
                    non-falsey-option $ fn (opt)
                      fn-type $ Fn (Option schema/MessageField)
                        -> $ Option schema/MessageField
                      match opt
                        (:some value)
                          match value
                            (Option opt-str)
                              match opt-str
                                (:some _) (Some value)
                                (:none) None
                            (Bool b)
                              if b (Some value) None
                            _ $ Some value
                        (:none) None
                    token $ non-falsey-option $ get data :token
                    message-id $ non-falsey-option $ get data :id
                  match token
                    (:some token-value)
                      filter-map-kv messages $ fn (key message)
                        if
                          = (Some token-value) (get message :token)
                          MapEntryDecision :drop
                          MapEntryDecision :keep key message
                    (:none)
                      match message-id
                        (:some id)
                          match (try-decode-map-as id respo.schema/CoordKey)
                            (:ok key) (.dissoc messages key)
                            (:err _) messages
                        (:none) messages
              true messages
          :examples $ []
            quote $ assert= 1 $ count
              respo-message.updater/update-messages ({}) respo-message.action/create
                {} $ :text |Hello
                , |id-1 1234567890
            quote $ assert= 0 $ count
              respo-message.updater/update-messages
                {} $ :id-1 $ {} (:text |Old)
                , respo-message.action/clear nil |id-2 1234567891
          :schema $ quote $ Fn
            Map respo.schema/CoordKey $ Map Tag schema/MessageField
            , Action Payload respo.schema/CoordKey Number
              -> $ Map respo.schema/CoordKey $ Map Tag schema/MessageField
              :generics Action Payload
              :open :decode
          :tests $ []
            %{} 'TestEntry (:name |creates-message)
              :code $ quote $ assert= 1
                count $ update-messages ({}) action/create
                  {} $ :text |Hello
                  , |id-1 1234567890
              :tags $ #{} :fast :unit
            %{} 'TestEntry (:name |removes-message-by-token)
              :code $ quote $ assert= 0
                count $ update-messages
                  {} $ :old $ {} (:token |gone)
                  , action/remove-one
                    {} $ :token |gone
                    , |id-2 1234567891
              :tags $ #{} :fast :unit
            %{} 'TestEntry (:name |falsey-token-removes-only-requested-id)
              :code $ quote $ let
                  check $ fn (token)
                    fn-type $ Fn schema/MessageField $ -> Unit
                    let
                        messages $ {}
                          :a $ decode-map-as
                            {} (:id :a) (:token token)
                            Map Tag schema/MessageField
                          :b $ decode-map-as
                            {} (:id :b) (:token token)
                            Map Tag schema/MessageField
                        expected $ {} $ :b
                          decode-map-as
                            {} (:id :b) (:token token)
                            Map Tag schema/MessageField
                      assert= expected $ update-messages messages action/remove-one
                        {} (:id :a) (:token token)
                        , |op 0
                      , &unit
                check None
                check false
              :tags $ #{} :fast :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-message.updater $ :require (respo-message.schema :as schema) (respo-message.action :as action)
